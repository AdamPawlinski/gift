from typing import Annotated, Literal
from uuid import UUID

from pydantic import AnyHttpUrl, BaseModel, EmailStr, Field, StringConstraints, field_validator

DrawName = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=50)]
Username = Annotated[str, StringConstraints(strip_whitespace=True, min_length=2, max_length=30)]
GiftName = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=50)]
GiftDescription = Annotated[str, StringConstraints(strip_whitespace=True, max_length=500)]
WishlistLink = Annotated[AnyHttpUrl, Field(max_length=2048)]


class RegisterRequest(BaseModel):
    email: EmailStr
    password: Annotated[str, StringConstraints(min_length=6, max_length=72)]
    username: Username


class RegisterResponse(BaseModel):
    id: UUID


class DeleteAccountRequest(BaseModel):
    password: Annotated[str, StringConstraints(min_length=1, max_length=72)]


class CreateDrawRequest(BaseModel):
    name: DrawName


class DrawSummary(BaseModel):
    id: UUID
    name: str
    members: int


class Me(BaseModel):
    id: UUID
    username: str
    email: str
    draw_id: UUID | None = None
    draw_name: str | None = None
    is_master: bool = False


class LotteryCurrent(BaseModel):
    status: Literal["no_draw", "not_started", "finished"]
    lottery_id: UUID | None = None
    participated: bool = False
    receiver_username: str | None = None


class LotteryCreated(BaseModel):
    lottery_id: UUID


class Participant(BaseModel):
    username: str


class WishlistGiftRequest(BaseModel):
    name: GiftName
    description: GiftDescription | None = None
    links: list[WishlistLink] = Field(default_factory=list, max_length=10)

    @field_validator("description")
    @classmethod
    def empty_description_is_none(cls, value: str | None) -> str | None:
        return value or None

    @field_validator("links")
    @classmethod
    def links_are_unique(cls, value: list[AnyHttpUrl]) -> list[AnyHttpUrl]:
        normalized = [str(link) for link in value]
        if len(normalized) != len(set(normalized)):
            raise ValueError("links must be unique")
        return value


class WishlistGift(BaseModel):
    id: UUID
    name: str
    description: str | None
    links: list[str]


class Wishlist(BaseModel):
    exists: bool
    gifts: list[WishlistGift]


class WishlistMutationResponse(BaseModel):
    notification: Literal["sent", "not_applicable", "failed"]
