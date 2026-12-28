from contextlib import asynccontextmanager
from uuid import uuid4

import pytest
from fastapi.testclient import TestClient
from psycopg import errors

from app import email
from app.auth import get_current_profile
from app.config import get_settings
from app.db import get_conn
from app.main import app
from app.schemas import Me


class FakeCursor:
    def __init__(self, rows):
        self.rows = rows

    async def fetchone(self):
        return self.rows[0] if self.rows else None

    async def fetchall(self):
        return self.rows

    async def executemany(self, *_):
        pass

    async def __aenter__(self):
        return self

    async def __aexit__(self, *_):
        pass


class FakeConn:
    """Replays scripted results in the order the endpoint runs its queries.

    An Exception in the script is raised instead of returned.
    """

    def __init__(self, script):
        self.script = list(script)
        self.executions = []
        self.committed = False

    async def execute(self, query, params=None):
        self.executions.append((query, params))
        item = self.script.pop(0)
        if isinstance(item, Exception):
            raise item
        return FakeCursor(item)

    async def commit(self):
        self.committed = True

    def cursor(self):
        return FakeCursor([])

    @asynccontextmanager
    async def transaction(self):
        yield


class FakeSettings:
    min_participants = 3
    email_cooldown_minutes = 10
    app_url = "https://gift.example.com"


def make_me(is_master=False, in_draw=True):
    return Me(
        id=uuid4(),
        username="Ala",
        email="ala@example.com",
        draw_id=uuid4() if in_draw else None,
        draw_name="Rodzina" if in_draw else None,
        is_master=is_master,
    )


@pytest.fixture
def client():
    app.dependency_overrides[get_settings] = lambda: FakeSettings()
    yield TestClient(app)
    app.dependency_overrides.clear()


def as_user(me, script):
    conn = FakeConn(script)
    app.dependency_overrides[get_current_profile] = lambda: me
    app.dependency_overrides[get_conn] = lambda: conn
    return conn


def test_list_draws(client):
    draw_id = uuid4()
    as_user(make_me(in_draw=False), [[{"id": draw_id, "name": "Rodzina", "members": 2}]])

    response = client.get("/api/draws")

    assert response.status_code == 200
    assert response.json() == [{"id": str(draw_id), "name": "Rodzina", "members": 2}]


def test_create_draw(client):
    draw_id = uuid4()
    conn = as_user(
        make_me(in_draw=False),
        [[{"id": draw_id, "name": "Rodzina"}], [{"id": uuid4()}], []],
    )
    response = client.post("/api/draws", json={"name": "  Rodzina  "})

    assert response.status_code == 201
    assert response.json() == {"id": str(draw_id), "name": "Rodzina", "members": 1}
    assert conn.executions[0][1][0] == "Rodzina"


@pytest.mark.parametrize("name", ["", "   ", "a" * 51])
def test_create_draw_rejects_invalid_names(client, name):
    as_user(make_me(in_draw=False), [])
    assert client.post("/api/draws", json={"name": name}).status_code == 422


def test_master_endpoints_forbidden_for_regular_user(client):
    as_user(make_me(), [])
    assert client.post("/api/lottery").status_code == 403
    assert client.delete("/api/lottery/current").status_code == 403
    assert client.get("/api/participants").status_code == 403


def test_start_needs_enough_participants(client):
    as_user(make_me(True), [[], [{"id": uuid4()}, {"id": uuid4()}]])
    response = client.post("/api/lottery")
    assert response.status_code == 400
    assert response.json()["detail"] == "not_enough_participants"


def test_start_conflicts_when_lottery_active(client):
    ids = [{"id": uuid4()} for _ in range(3)]
    as_user(make_me(True), [[], ids, errors.UniqueViolation()])
    response = client.post("/api/lottery")
    assert response.status_code == 409
    assert response.json()["detail"] == "lottery_active"


def test_start_creates_lottery(client):
    lottery_id = uuid4()
    ids = [{"id": uuid4()} for _ in range(3)]
    as_user(make_me(True), [[], ids, [{"id": lottery_id}], []])
    response = client.post("/api/lottery")
    assert response.status_code == 201
    assert response.json() == {"lottery_id": str(lottery_id)}


def test_current_not_started(client):
    as_user(make_me(), [[]])
    assert client.get("/api/lottery/current").json()["status"] == "not_started"


def test_current_finished_with_result(client):
    lottery_id = uuid4()
    as_user(make_me(), [[{"id": lottery_id}], [{"username": "Bartek"}]])
    body = client.get("/api/lottery/current").json()
    assert body == {
        "status": "finished",
        "lottery_id": str(lottery_id),
        "participated": True,
        "receiver_username": "Bartek",
    }


def test_current_finished_for_late_registered_user(client):
    as_user(make_me(), [[{"id": uuid4()}], []])
    body = client.get("/api/lottery/current").json()
    assert body["status"] == "finished"
    assert body["participated"] is False
    assert body["receiver_username"] is None


def test_cancel_without_active_lottery(client):
    as_user(make_me(True), [[]])
    response = client.delete("/api/lottery/current")
    assert response.status_code == 404
    assert response.json()["detail"] == "no_active_lottery"


def test_cancel_returns_no_content(client):
    as_user(make_me(True), [[{"id": uuid4()}], []])
    assert client.delete("/api/lottery/current").status_code == 204


def test_email_rate_limited(client):
    as_user(make_me(), [[{"id": uuid4()}], [{"username": "Bartek"}], [{"e": True}]])
    response = client.post("/api/lottery/current/email")
    assert response.status_code == 429
    assert response.json()["detail"] == "rate_limited"


def test_email_without_result(client):
    as_user(make_me(), [[]])
    assert client.post("/api/lottery/current/email").status_code == 404


def test_email_sent(client, monkeypatch):
    sent = []

    async def fake_send(to, username, receiver):
        sent.append((to, username, receiver))

    monkeypatch.setattr(email, "send_result", fake_send)
    as_user(make_me(), [[{"id": uuid4()}], [{"username": "Bartek"}], [{"e": False}], []])
    assert client.post("/api/lottery/current/email").status_code == 202
    assert sent == [("ala@example.com", "Ala", "Bartek")]


class FakeAdmin:
    def __init__(self, error=None):
        self.deleted = []
        self.error = error
        self.auth = type("A", (), {"admin": self})()

    def delete_user(self, user_id):
        if self.error:
            raise self.error
        self.deleted.append(user_id)


def delete_setup(monkeypatch, valid=True, admin=None):
    from app.routers import me as me_router

    async def fake_verify(email, password):
        return valid

    admin = admin or FakeAdmin()
    monkeypatch.setattr(me_router, "verify_password", fake_verify)
    monkeypatch.setattr(me_router, "get_admin_client", lambda: admin)
    return admin


def test_delete_account_wrong_password(client, monkeypatch):
    admin = delete_setup(monkeypatch, valid=False)
    conn = as_user(make_me(), [])
    response = client.post("/api/me/delete", json={"password": "bad"})
    assert response.status_code == 403
    assert response.json()["detail"] == "wrong_password"
    assert admin.deleted == [] and conn.script == []


def test_delete_account_without_draw(client, monkeypatch):
    admin = delete_setup(monkeypatch)
    me = make_me(in_draw=False)
    conn = as_user(me, [[], [], []])
    response = client.post("/api/me/delete", json={"password": "pw"})
    assert response.status_code == 204
    assert admin.deleted == [str(me.id)]
    assert conn.script == []
    assert not any("update lotteries" in query for query, _ in conn.executions)


def test_delete_account_member_cancels_lottery(client, monkeypatch):
    admin = delete_setup(monkeypatch)
    me = make_me()
    conn = as_user(me, [[{"id": uuid4()}], [], [], [], [], [], []])
    response = client.post("/api/me/delete", json={"password": "pw"})
    assert response.status_code == 204
    assert admin.deleted == [str(me.id)]
    assert conn.script == []
    assert conn.executions[0][1] == (me.id, me.draw_id)
    assert "update profiles set draw_id = null" in conn.executions[2][0]
    assert "draw_left" in conn.executions[3][1][2]


def test_delete_account_master_closes_draw(client, monkeypatch):
    admin = delete_setup(monkeypatch)
    me = make_me(is_master=True)
    conn = as_user(me, [[{"id": uuid4()}], [], [], [], [], [], [], []])
    response = client.post("/api/me/delete", json={"password": "pw"})
    assert response.status_code == 204
    assert admin.deleted == [str(me.id)]
    assert conn.script == []
    assert conn.executions[0][1] == (me.id, me.draw_id)
    assert "update draws set closed_at" in conn.executions[2][0]
    assert "update profiles set draw_id = null" in conn.executions[3][0]
    assert "draw_closed" in conn.executions[4][1][2]


def test_delete_account_auth_failure(client, monkeypatch):
    from supabase_auth.errors import AuthApiError

    delete_setup(monkeypatch, admin=FakeAdmin(AuthApiError("boom", 500, "unexpected_failure")))
    as_user(make_me(), [[], [], [], [], [], []])
    response = client.post("/api/me/delete", json={"password": "pw"})
    assert response.status_code == 502
    assert response.json()["detail"] == "delete_failed"


def test_delete_account_requires_password(client):
    as_user(make_me(), [])
    assert client.post("/api/me/delete", json={}).status_code == 422


@pytest.mark.parametrize(
    ("status_code", "expected"), [(200, True), (400, False)]
)
async def test_verify_password(monkeypatch, status_code, expected):
    import httpx

    from app import supabase_admin

    transport = httpx.MockTransport(lambda request: httpx.Response(status_code))
    real = httpx.AsyncClient
    monkeypatch.setattr(
        supabase_admin.httpx, "AsyncClient", lambda **kw: real(transport=transport, **kw)
    )
    assert await supabase_admin.verify_password("a@example.com", "pw") is expected


async def test_verify_password_upstream_error(monkeypatch):
    import httpx
    from fastapi import HTTPException

    from app import supabase_admin

    transport = httpx.MockTransport(lambda request: httpx.Response(500))
    real = httpx.AsyncClient
    monkeypatch.setattr(
        supabase_admin.httpx, "AsyncClient", lambda **kw: real(transport=transport, **kw)
    )
    with pytest.raises(HTTPException) as exc:
        await supabase_admin.verify_password("a@example.com", "pw")
    assert exc.value.status_code == 502


async def test_wishlist_email_contains_only_notice_and_application_link(monkeypatch):
    import json

    import httpx

    class Settings:
        brevo_api_key = "api-key"
        email_sender_name = "Losowanie prezentów"
        email_sender_address = "sender@example.com"

    requests = []
    transport = httpx.MockTransport(
        lambda request: (requests.append(request) or httpx.Response(201))
    )
    real_client = httpx.AsyncClient
    monkeypatch.setattr(email, "get_settings", lambda: Settings())
    monkeypatch.setattr(
        email.httpx, "AsyncClient", lambda **kwargs: real_client(transport=transport, **kwargs)
    )

    await email.send_wishlist_changed(
        "giver@example.com", "<Bartek>", "https://gift.example.com"
    )

    payload = json.loads(requests[0].read())
    assert payload["to"] == [{"email": "giver@example.com", "name": "<Bartek>"}]
    assert payload["subject"] == "Lista życzeń została zaktualizowana"
    assert payload["htmlContent"] == (
        "<p>Cześć &lt;Bartek&gt;!</p>"
        "<p>Osoba, którą wylosowałeś/aś, zaktualizowała listę życzeń.</p>"
        '<p><a href="https://gift.example.com">Otwórz aplikację</a>, aby ją sprawdzić.</p>'
    )


def test_get_my_wishlist_distinguishes_missing_list(client):
    as_user(make_me(), [[]])
    response = client.get("/api/wishlist/me")
    assert response.status_code == 200
    assert response.json() == {"exists": False, "gifts": []}


def test_create_wishlist_notifies_only_after_commit(client, monkeypatch):
    from app.routers import wishlist as wishlist_router

    me = make_me()
    conn = as_user(me, [[], []])
    sent = []

    async def send_changed(to, username, app_url):
        assert conn.committed
        sent.append((to, username, app_url))

    monkeypatch.setattr(wishlist_router.email, "send_wishlist_changed", send_changed)
    response = client.post("/api/wishlist/me")
    assert response.status_code == 201
    assert response.json() == {"notification": "not_applicable"}
    assert sent == []


def test_create_gift_keeps_saved_change_when_email_fails(client, monkeypatch):
    from fastapi import HTTPException

    from app.routers import wishlist as wishlist_router

    me = make_me()
    conn = as_user(
        me,
        [
            [{"profile_id": me.id}],
            [{"gift_count": 0}],
            [{"id": uuid4()}],
            [],
            [{"email": "giver@example.com", "username": "Bartek"}],
        ],
    )
    sent = []

    async def fail_email(to, username, app_url):
        assert conn.committed
        sent.append((to, username, app_url))
        raise HTTPException(502, "email_failed")

    monkeypatch.setattr(wishlist_router.email, "send_wishlist_changed", fail_email)
    response = client.post(
        "/api/wishlist/me/gifts",
        json={
            "name": "Książka",
            "description": "Fantasy",
            "links": ["https://example.com/book"],
        },
    )
    assert response.status_code == 201
    assert response.json() == {"notification": "failed"}
    assert sent == [("giver@example.com", "Bartek", "https://gift.example.com")]


@pytest.mark.parametrize(
    "gift",
    [
        {"name": ""},
        {"name": "x" * 51},
        {"name": "Książka", "description": "x" * 501},
        {"name": "Książka", "links": ["ftp://example.com/book"]},
        {"name": "Książka", "links": ["https://example.com"] * 11},
        {"name": "Książka", "links": ["https://example.com", "https://example.com/"]},
    ],
)
def test_create_gift_validates_input_before_database_access(client, gift):
    conn = as_user(make_me(), [])
    response = client.post("/api/wishlist/me/gifts", json=gift)
    assert response.status_code == 422
    assert conn.script == []


def test_recipient_can_read_only_the_active_draw_target_wishlist(client):
    recipient_id = uuid4()
    gift_id = uuid4()
    as_user(
        make_me(),
        [
            [{"profile_id": recipient_id}],
            [
                {
                    "id": gift_id,
                    "name": "Książka",
                    "description": None,
                    "links": ["https://example.com/book"],
                }
            ],
        ],
    )
    response = client.get("/api/wishlist/recipient")
    assert response.status_code == 200
    assert response.json() == {
        "exists": True,
        "gifts": [
            {
                "id": str(gift_id),
                "name": "Książka",
                "description": None,
                "links": ["https://example.com/book"],
            }
        ],
    }


def test_recipient_wishlist_requires_active_lottery_result(client):
    as_user(make_me(), [[]])
    response = client.get("/api/wishlist/recipient")
    assert response.status_code == 404
    assert response.json()["detail"] == "no_result"


def test_cannot_update_another_users_gift(client):
    me = make_me()
    conn = as_user(me, [[{"profile_id": me.id}], []])
    response = client.patch(
        f"/api/wishlist/me/gifts/{uuid4()}",
        json={"name": "Książka"},
    )
    assert response.status_code == 404
    assert response.json()["detail"] == "gift_not_found"
    assert conn.script == []
