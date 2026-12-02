import logging
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, status
from psycopg import AsyncConnection, errors

from app import email
from app.auth import get_current_profile
from app.config import Settings, get_settings
from app.db import get_conn
from app.schemas import (
    Me,
    Wishlist,
    WishlistGift,
    WishlistGiftRequest,
    WishlistLink,
    WishlistMutationResponse,
)

router = APIRouter(prefix="/wishlist", tags=["wishlist"])
logger = logging.getLogger(__name__)


async def _load_gifts(conn: AsyncConnection, profile_id: UUID) -> list[WishlistGift]:
    cur = await conn.execute(
        "select g.id, g.name, g.description,"
        " coalesce((select jsonb_agg(l.url order by l.position)"
        " from wishlist_links l where l.gift_id = g.id), '[]'::jsonb) as links"
        " from wishlist_gifts g where g.wishlist_profile_id = %s"
        " order by g.created_at, g.id",
        (profile_id,),
    )
    return [WishlistGift(**row) for row in await cur.fetchall()]


async def _lock_wishlist(conn: AsyncConnection, profile_id: UUID) -> None:
    cur = await conn.execute(
        "select profile_id from wishlists where profile_id = %s for update", (profile_id,)
    )
    if await cur.fetchone() is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "no_wishlist")


async def _add_links(conn: AsyncConnection, gift_id: UUID, links: list[WishlistLink]) -> None:
    if links:
        async with conn.cursor() as cur:
            await cur.executemany(
                "insert into wishlist_links (gift_id, position, url) values (%s, %s, %s)",
                [(gift_id, index, str(url)) for index, url in enumerate(links)],
            )


async def _notify_giver(
    conn: AsyncConnection, profile_id: UUID, settings: Settings
) -> str:
    cur = await conn.execute(
        "select p.email, p.username from lottery_results r"
        " join lotteries l on l.id = r.lottery_id"
        " join profiles p on p.id = r.giver_id"
        " where l.status = 'finished' and r.receiver_id = %s",
        (profile_id,),
    )
    giver = await cur.fetchone()
    if giver is None:
        return "not_applicable"

    try:
        await email.send_wishlist_changed(giver["email"], giver["username"], settings.app_url)
    except HTTPException as exc:
        if exc.status_code != status.HTTP_502_BAD_GATEWAY or exc.detail != "email_failed":
            raise
        logger.warning("Wishlist notification email could not be sent")
        return "failed"
    return "sent"


@router.get("/me", response_model=Wishlist)
async def get_my_wishlist(
    profile: Me = Depends(get_current_profile), conn: AsyncConnection = Depends(get_conn)
):
    cur = await conn.execute(
        "select profile_id from wishlists where profile_id = %s", (profile.id,)
    )
    if await cur.fetchone() is None:
        return Wishlist(exists=False, gifts=[])
    return Wishlist(exists=True, gifts=await _load_gifts(conn, profile.id))


@router.post(
    "/me",
    response_model=WishlistMutationResponse,
    status_code=status.HTTP_201_CREATED,
)
async def create_my_wishlist(
    profile: Me = Depends(get_current_profile),
    conn: AsyncConnection = Depends(get_conn),
    settings: Settings = Depends(get_settings),
):
    try:
        async with conn.transaction():
            await conn.execute(
                "insert into wishlists (profile_id) values (%s)", (profile.id,)
            )
    except errors.UniqueViolation:
        raise HTTPException(status.HTTP_409_CONFLICT, "wishlist_exists") from None
    await conn.commit()
    notification = await _notify_giver(conn, profile.id, settings)
    return WishlistMutationResponse(notification=notification)


@router.delete("/me", response_model=WishlistMutationResponse)
async def delete_my_wishlist(
    profile: Me = Depends(get_current_profile),
    conn: AsyncConnection = Depends(get_conn),
    settings: Settings = Depends(get_settings),
):
    async with conn.transaction():
        cur = await conn.execute(
            "delete from wishlists where profile_id = %s returning profile_id", (profile.id,)
        )
        if await cur.fetchone() is None:
            raise HTTPException(status.HTTP_404_NOT_FOUND, "no_wishlist")
    await conn.commit()
    notification = await _notify_giver(conn, profile.id, settings)
    return WishlistMutationResponse(notification=notification)


@router.get("/recipient", response_model=Wishlist)
async def get_recipient_wishlist(
    profile: Me = Depends(get_current_profile), conn: AsyncConnection = Depends(get_conn)
):
    cur = await conn.execute(
        "select w.profile_id from lottery_results r"
        " join lotteries l on l.id = r.lottery_id"
        " left join wishlists w on w.profile_id = r.receiver_id"
        " where l.status = 'finished' and r.giver_id = %s",
        (profile.id,),
    )
    recipient = await cur.fetchone()
    if recipient is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "no_result")
    if recipient["profile_id"] is None:
        return Wishlist(exists=False, gifts=[])
    return Wishlist(
        exists=True, gifts=await _load_gifts(conn, recipient["profile_id"])
    )


@router.post(
    "/me/gifts",
    response_model=WishlistMutationResponse,
    status_code=status.HTTP_201_CREATED,
)
async def create_gift(
    body: WishlistGiftRequest,
    profile: Me = Depends(get_current_profile),
    conn: AsyncConnection = Depends(get_conn),
    settings: Settings = Depends(get_settings),
):
    try:
        async with conn.transaction():
            await _lock_wishlist(conn, profile.id)
            cur = await conn.execute(
                "select count(*) as gift_count from wishlist_gifts"
                " where wishlist_profile_id = %s",
                (profile.id,),
            )
            if (await cur.fetchone())["gift_count"] >= 50:
                raise HTTPException(status.HTTP_409_CONFLICT, "gift_limit_reached")
            cur = await conn.execute(
                "insert into wishlist_gifts (wishlist_profile_id, name, description)"
                " values (%s, %s, %s) returning id",
                (profile.id, body.name, body.description),
            )
            gift_id = (await cur.fetchone())["id"]
            await _add_links(conn, gift_id, body.links)
            await conn.execute(
                "update wishlists set updated_at = now() where profile_id = %s",
                (profile.id,),
            )
    except errors.CheckViolation as exc:
        if exc.diag.constraint_name == "wishlist_gifts_limit":
            raise HTTPException(status.HTTP_409_CONFLICT, "gift_limit_reached") from None
        raise
    await conn.commit()
    notification = await _notify_giver(conn, profile.id, settings)
    return WishlistMutationResponse(notification=notification)


@router.patch(
    "/me/gifts/{gift_id}",
    response_model=WishlistMutationResponse,
)
async def update_gift(
    gift_id: UUID,
    body: WishlistGiftRequest,
    profile: Me = Depends(get_current_profile),
    conn: AsyncConnection = Depends(get_conn),
    settings: Settings = Depends(get_settings),
):
    async with conn.transaction():
        await _lock_wishlist(conn, profile.id)
        cur = await conn.execute(
            "update wishlist_gifts set name = %s, description = %s, updated_at = now()"
            " where id = %s and wishlist_profile_id = %s returning id",
            (body.name, body.description, gift_id, profile.id),
        )
        if await cur.fetchone() is None:
            raise HTTPException(status.HTTP_404_NOT_FOUND, "gift_not_found")
        await conn.execute("delete from wishlist_links where gift_id = %s", (gift_id,))
        await _add_links(conn, gift_id, body.links)
        await conn.execute(
            "update wishlists set updated_at = now() where profile_id = %s",
            (profile.id,),
        )
    await conn.commit()
    notification = await _notify_giver(conn, profile.id, settings)
    return WishlistMutationResponse(notification=notification)


@router.delete(
    "/me/gifts/{gift_id}",
    response_model=WishlistMutationResponse,
)
async def delete_gift(
    gift_id: UUID,
    profile: Me = Depends(get_current_profile),
    conn: AsyncConnection = Depends(get_conn),
    settings: Settings = Depends(get_settings),
):
    async with conn.transaction():
        await _lock_wishlist(conn, profile.id)
        cur = await conn.execute(
            "delete from wishlist_gifts where id = %s and wishlist_profile_id = %s returning id",
            (gift_id, profile.id),
        )
        if await cur.fetchone() is None:
            raise HTTPException(status.HTTP_404_NOT_FOUND, "gift_not_found")
        await conn.execute(
            "update wishlists set updated_at = now() where profile_id = %s",
            (profile.id,),
        )
    await conn.commit()
    notification = await _notify_giver(conn, profile.id, settings)
    return WishlistMutationResponse(notification=notification)
