SET session_replication_role = replica;

--
-- PostgreSQL database dump
--

-- \restrict 6bv5cpfJrNlG2qYjgpU9gMIC2vhpLM2HjDAz0PgEXbmLFMgyc1bJEsD2jRFVh48

-- Dumped from database version 17.11
-- Dumped by pg_dump version 17.11

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Data for Name: audit_log_entries; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: custom_oauth_providers; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: flow_state; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: users; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

INSERT INTO "auth"."users" ("instance_id", "id", "aud", "role", "email", "encrypted_password", "email_confirmed_at", "invited_at", "confirmation_token", "confirmation_sent_at", "recovery_token", "recovery_sent_at", "email_change_token_new", "email_change", "email_change_sent_at", "last_sign_in_at", "raw_app_meta_data", "raw_user_meta_data", "is_super_admin", "created_at", "updated_at", "phone", "phone_confirmed_at", "phone_change", "phone_change_token", "phone_change_sent_at", "email_change_token_current", "email_change_confirm_status", "banned_until", "reauthentication_token", "reauthentication_sent_at", "is_sso_user", "deleted_at", "is_anonymous") VALUES
	('00000000-0000-0000-0000-000000000000', 'dd1b337b-2655-438b-a4d3-4f23383d022d', 'authenticated', 'authenticated', 'jkarola@op.pl', '$2a$10$5hvzIQ7k0v55wxGSnqDOiuDLsTvNxr55e/CU1UMiD81KHNCBLggMK', '2026-11-21 22:53:59.990251+00', NULL, '', NULL, '', NULL, '', '', NULL, '2026-11-21 22:54:00.955709+00', '{"provider": "email", "providers": ["email"]}', '{"username": "Karolina", "email_verified": true}', NULL, '2026-11-21 22:53:59.946319+00', '2026-11-22 18:52:56.056311+00', NULL, NULL, '', '', NULL, '', 0, NULL, '', NULL, false, NULL, false),
	('00000000-0000-0000-0000-000000000000', 'f785f46b-9eb6-4365-9f67-4a1065bfedb5', 'authenticated', 'authenticated', 'gpawlinski@wp.pl', '$2a$10$PBC0hXPXY27yoXfahknVq.pXe76za5D.mQWLFm4co.CEE1gR9JXYy', '2026-11-22 13:54:50.935662+00', NULL, '', NULL, '', NULL, '', '', NULL, '2026-11-22 13:54:51.852242+00', '{"provider": "email", "providers": ["email"]}', '{"username": "Grzegorz", "email_verified": true}', NULL, '2026-11-22 13:54:50.871994+00', '2026-11-24 04:42:53.311102+00', NULL, NULL, '', '', NULL, '', 0, NULL, '', NULL, false, NULL, false),
	('00000000-0000-0000-0000-000000000000', 'c08837e8-f512-4981-bb5e-6ad3d557daa1', 'authenticated', 'authenticated', 'annpawlin53@gmail.com', '$2a$10$sdgN2cc.GcNcbu31TYdliOaugMJ0SGlYBUp3jhJ9Jtdm3uM/LFq/q', '2026-11-21 17:20:52.574965+00', NULL, '', NULL, '', NULL, '', '', NULL, '2026-11-24 22:06:16.64362+00', '{"provider": "email", "providers": ["email"]}', '{"username": "Rodzice", "email_verified": true}', NULL, '2026-11-21 17:20:52.516937+00', '2026-11-24 22:06:16.717545+00', NULL, NULL, '', '', NULL, '', 0, NULL, '', NULL, false, NULL, false),
	('00000000-0000-0000-0000-000000000000', '3ffb683a-dbec-4d0c-b1cc-0f91dffd5de0', 'authenticated', 'authenticated', 'gift-me-fea2.esophagus437@passmail.net', '$2a$10$r/eHG.1lrGSe6LBKmgZG5.WYyiQrIFt0oFJpVQ8Hk4/nQtW4jPDQq', '2026-11-18 21:38:42.686575+00', NULL, '', NULL, '', NULL, '', '', NULL, '2026-11-24 22:06:28.648937+00', '{"provider": "email", "providers": ["email"]}', '{"username": "Adam", "email_verified": true}', NULL, '2026-11-18 21:38:42.663177+00', '2026-11-24 22:06:28.651107+00', NULL, NULL, '', '', NULL, '', 0, NULL, '', NULL, false, NULL, false);


--
-- Data for Name: identities; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

INSERT INTO "auth"."identities" ("provider_id", "user_id", "identity_data", "provider", "last_sign_in_at", "created_at", "updated_at", "id") VALUES
	('3ffb683a-dbec-4d0c-b1cc-0f91dffd5de0', '3ffb683a-dbec-4d0c-b1cc-0f91dffd5de0', '{"sub": "3ffb683a-dbec-4d0c-b1cc-0f91dffd5de0", "email": "gift-me-fea2.esophagus437@passmail.net", "email_verified": false, "phone_verified": false}', 'email', '2026-11-18 21:38:42.681494+00', '2026-11-18 21:38:42.681555+00', '2026-11-18 21:38:42.681555+00', '4d01c7bc-b6a4-451e-a30c-793b4f5ad4ec'),
	('c08837e8-f512-4981-bb5e-6ad3d557daa1', 'c08837e8-f512-4981-bb5e-6ad3d557daa1', '{"sub": "c08837e8-f512-4981-bb5e-6ad3d557daa1", "email": "annpawlin53@gmail.com", "email_verified": false, "phone_verified": false}', 'email', '2026-11-21 17:20:52.552467+00', '2026-11-21 17:20:52.552516+00', '2026-11-21 17:20:52.552516+00', '85c471b1-2e79-4d76-a320-892886bd23c4'),
	('dd1b337b-2655-438b-a4d3-4f23383d022d', 'dd1b337b-2655-438b-a4d3-4f23383d022d', '{"sub": "dd1b337b-2655-438b-a4d3-4f23383d022d", "email": "jkarola@op.pl", "email_verified": false, "phone_verified": false}', 'email', '2026-11-21 22:53:59.973595+00', '2026-11-21 22:53:59.973652+00', '2026-11-21 22:53:59.973652+00', 'f4b3aee8-8b6d-48b8-aef4-9d1f679ad106'),
	('f785f46b-9eb6-4365-9f67-4a1065bfedb5', 'f785f46b-9eb6-4365-9f67-4a1065bfedb5', '{"sub": "f785f46b-9eb6-4365-9f67-4a1065bfedb5", "email": "gpawlinski@wp.pl", "email_verified": false, "phone_verified": false}', 'email', '2026-11-22 13:54:50.913792+00', '2026-11-22 13:54:50.913864+00', '2026-11-22 13:54:50.913864+00', '91f0c4bf-dd5f-44ae-aeec-f91fcfaa13a4');


--
-- Data for Name: instances; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: oauth_clients; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: sessions; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

INSERT INTO "auth"."sessions" ("id", "user_id", "created_at", "updated_at", "factor_id", "aal", "not_after", "refreshed_at", "user_agent", "ip", "tag", "oauth_client_id", "refresh_token_hmac_key", "refresh_token_counter", "scopes") VALUES
	('1d8ec29d-2a47-45be-a044-b0d5bfc8a103', 'dd1b337b-2655-438b-a4d3-4f23383d022d', '2026-11-21 22:54:00.956419+00', '2026-11-22 18:52:56.076572+00', NULL, 'aal1', NULL, '2026-11-22 18:52:56.076458', 'Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Mobile Safari/537.36', '185.72.184.221', NULL, NULL, NULL, NULL, NULL),
	('40d99498-4f4d-4b90-aab5-086d3113197d', 'f785f46b-9eb6-4365-9f67-4a1065bfedb5', '2026-11-22 13:54:51.853491+00', '2026-11-24 04:42:53.331448+00', NULL, 'aal1', NULL, '2026-11-24 04:42:53.331358', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '185.32.147.142', NULL, NULL, NULL, NULL, NULL);


--
-- Data for Name: mfa_amr_claims; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

INSERT INTO "auth"."mfa_amr_claims" ("session_id", "created_at", "updated_at", "authentication_method", "id") VALUES
	('1d8ec29d-2a47-45be-a044-b0d5bfc8a103', '2026-11-21 22:54:00.996251+00', '2026-11-21 22:54:00.996251+00', 'password', '55ea7973-a96f-481d-9396-88ea5ec44c84'),
	('40d99498-4f4d-4b90-aab5-086d3113197d', '2026-11-22 13:54:51.897871+00', '2026-11-22 13:54:51.897871+00', 'password', '0390928a-7e19-4145-aa53-63d8299864ed');


--
-- Data for Name: mfa_factors; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: mfa_challenges; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: mfa_recovery_code_sets; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: mfa_recovery_codes; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: oauth_authorizations; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: oauth_client_states; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: oauth_consents; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: one_time_tokens; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: refresh_tokens; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

INSERT INTO "auth"."refresh_tokens" ("instance_id", "id", "token", "user_id", "revoked", "created_at", "updated_at", "parent", "session_id") VALUES
	('00000000-0000-0000-0000-000000000000', 59, 'l5rcme5wefsy', 'dd1b337b-2655-438b-a4d3-4f23383d022d', true, '2026-11-21 22:54:00.973319+00', '2026-11-22 15:11:14.647121+00', NULL, '1d8ec29d-2a47-45be-a044-b0d5bfc8a103'),
	('00000000-0000-0000-0000-000000000000', 61, 'lziuisez377l', 'dd1b337b-2655-438b-a4d3-4f23383d022d', true, '2026-11-22 15:11:14.666443+00', '2026-11-22 18:52:56.034239+00', 'l5rcme5wefsy', '1d8ec29d-2a47-45be-a044-b0d5bfc8a103'),
	('00000000-0000-0000-0000-000000000000', 63, 'ndplct4yfefl', 'dd1b337b-2655-438b-a4d3-4f23383d022d', false, '2026-11-22 18:52:56.047381+00', '2026-11-22 18:52:56.047381+00', 'lziuisez377l', '1d8ec29d-2a47-45be-a044-b0d5bfc8a103'),
	('00000000-0000-0000-0000-000000000000', 60, 't7cwy4bigpe4', 'f785f46b-9eb6-4365-9f67-4a1065bfedb5', true, '2026-11-22 13:54:51.876922+00', '2026-11-24 04:42:53.281944+00', NULL, '40d99498-4f4d-4b90-aab5-086d3113197d'),
	('00000000-0000-0000-0000-000000000000', 64, 'hm3pvnhnk6c6', 'f785f46b-9eb6-4365-9f67-4a1065bfedb5', false, '2026-11-24 04:42:53.301023+00', '2026-11-24 04:42:53.301023+00', 't7cwy4bigpe4', '40d99498-4f4d-4b90-aab5-086d3113197d');


--
-- Data for Name: sso_providers; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: saml_providers; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: saml_relay_states; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: scim_tokens; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: scim_users; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: sso_domains; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: webauthn_challenges; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: webauthn_credentials; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: profiles; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."profiles" ("id", "username", "email", "created_at", "deleted_at", "draw_id", "joined_at") VALUES
	('4d806144-df36-4920-a831-bd98e4db46c7', NULL, NULL, '2026-11-08 19:21:18.862387+00', '2026-11-18 21:23:33.22163+00', NULL, NULL),
	('83ade414-ae81-4256-bebe-b8dd0829256e', NULL, NULL, '2026-11-08 19:28:14.196658+00', '2026-11-18 21:31:07.712903+00', NULL, NULL),
	('a3df429c-0269-449a-9241-a05ddcec498c', NULL, NULL, '2026-11-08 19:30:27.671827+00', '2026-11-18 21:33:54.977301+00', NULL, NULL),
	('c6ac6936-2dfe-4cf6-89bc-6dc05c5ac8b6', NULL, NULL, '2026-11-20 20:08:35.327226+00', '2026-11-20 20:15:24.458725+00', NULL, NULL),
	('8fd3eeef-525e-4ecb-be14-f91178abb51f', NULL, NULL, '2026-11-20 20:06:50.966965+00', '2026-11-20 20:16:00.650064+00', NULL, NULL),
	('3ffb683a-dbec-4d0c-b1cc-0f91dffd5de0', 'Adam', 'gift-me-fea2.esophagus437@passmail.net', '2026-11-18 21:38:41.811512+00', NULL, '4ce4c40b-9587-48fd-a391-cc621b15c402', '2026-11-20 20:36:17.49741+00'),
	('c08837e8-f512-4981-bb5e-6ad3d557daa1', 'Rodzice', 'annpawlin53@gmail.com', '2026-11-21 17:20:51.253719+00', NULL, '4ce4c40b-9587-48fd-a391-cc621b15c402', '2026-11-21 17:21:12.069397+00'),
	('dd1b337b-2655-438b-a4d3-4f23383d022d', 'Karolina', 'jkarola@op.pl', '2026-11-21 22:53:58.648347+00', NULL, '4ce4c40b-9587-48fd-a391-cc621b15c402', '2026-11-21 22:54:21.918356+00'),
	('f785f46b-9eb6-4365-9f67-4a1065bfedb5', 'Grzegorz', 'gpawlinski@wp.pl', '2026-11-22 13:54:49.560772+00', NULL, '4ce4c40b-9587-48fd-a391-cc621b15c402', '2026-11-22 13:55:07.237436+00');


--
-- Data for Name: draws; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."draws" ("id", "name", "master_id", "created_at", "closed_at", "closed_by") VALUES
	('bbcb5061-59c3-49f7-ae9c-81e032d773e9', 'rodzina', '3ffb683a-dbec-4d0c-b1cc-0f91dffd5de0', '2026-11-20 20:05:33.148495+00', '2026-11-20 20:12:16.189929+00', '3ffb683a-dbec-4d0c-b1cc-0f91dffd5de0'),
	('8a9ced03-b4b9-471e-a330-0c86b55af263', 'Rodzina2', 'c6ac6936-2dfe-4cf6-89bc-6dc05c5ac8b6', '2026-11-20 20:12:53.993467+00', '2026-11-20 20:15:24.458725+00', 'c6ac6936-2dfe-4cf6-89bc-6dc05c5ac8b6'),
	('4ce4c40b-9587-48fd-a391-cc621b15c402', 'Prezenty świąteczne', '3ffb683a-dbec-4d0c-b1cc-0f91dffd5de0', '2026-11-20 20:36:17.49741+00', NULL, NULL);


--
-- Data for Name: lotteries; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."lotteries" ("id", "status", "started_by", "created_at", "cancelled_by", "cancelled_at", "draw_id") VALUES
	('63c221ac-d0ef-429f-a276-bfa605dcbf25', 'cancelled', '3ffb683a-dbec-4d0c-b1cc-0f91dffd5de0', '2026-11-20 20:09:40.696367+00', '3ffb683a-dbec-4d0c-b1cc-0f91dffd5de0', '2026-11-20 20:10:46.604829+00', 'bbcb5061-59c3-49f7-ae9c-81e032d773e9'),
	('f6af9b0c-95fa-4e53-81a7-3643af533e98', 'cancelled', 'c6ac6936-2dfe-4cf6-89bc-6dc05c5ac8b6', '2026-11-20 20:14:09.232033+00', 'c6ac6936-2dfe-4cf6-89bc-6dc05c5ac8b6', '2026-11-20 20:15:24.458725+00', '8a9ced03-b4b9-471e-a330-0c86b55af263'),
	('8c1a5283-9dca-495d-aa0a-735a7d7c02d3', 'finished', '3ffb683a-dbec-4d0c-b1cc-0f91dffd5de0', '2026-11-22 17:23:33.764668+00', NULL, NULL, '4ce4c40b-9587-48fd-a391-cc621b15c402');


--
-- Data for Name: lottery_logs; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."lottery_logs" ("id", "lottery_id", "actor_id", "action", "details", "created_at", "draw_id") OVERRIDING SYSTEM VALUE VALUES
	(33, NULL, '3ffb683a-dbec-4d0c-b1cc-0f91dffd5de0', 'draw_created', '{"name": "rodzina"}', '2026-11-20 20:05:33.148495+00', 'bbcb5061-59c3-49f7-ae9c-81e032d773e9'),
	(34, NULL, '8fd3eeef-525e-4ecb-be14-f91178abb51f', 'user_registered', '{}', '2026-11-20 20:06:50.966965+00', NULL),
	(35, NULL, 'c6ac6936-2dfe-4cf6-89bc-6dc05c5ac8b6', 'user_registered', '{}', '2026-11-20 20:08:35.327226+00', NULL),
	(36, NULL, 'c6ac6936-2dfe-4cf6-89bc-6dc05c5ac8b6', 'draw_joined', '{}', '2026-11-20 20:08:46.98808+00', 'bbcb5061-59c3-49f7-ae9c-81e032d773e9'),
	(37, NULL, '8fd3eeef-525e-4ecb-be14-f91178abb51f', 'draw_joined', '{}', '2026-11-20 20:09:07.806176+00', 'bbcb5061-59c3-49f7-ae9c-81e032d773e9'),
	(38, '63c221ac-d0ef-429f-a276-bfa605dcbf25', '3ffb683a-dbec-4d0c-b1cc-0f91dffd5de0', 'lottery_started', '{"participants": 3}', '2026-11-20 20:09:40.696367+00', 'bbcb5061-59c3-49f7-ae9c-81e032d773e9'),
	(39, '63c221ac-d0ef-429f-a276-bfa605dcbf25', '3ffb683a-dbec-4d0c-b1cc-0f91dffd5de0', 'result_email_sent', '{}', '2026-11-20 20:09:48.759222+00', 'bbcb5061-59c3-49f7-ae9c-81e032d773e9'),
	(40, '63c221ac-d0ef-429f-a276-bfa605dcbf25', '3ffb683a-dbec-4d0c-b1cc-0f91dffd5de0', 'lottery_cancelled', '{}', '2026-11-20 20:10:46.604829+00', 'bbcb5061-59c3-49f7-ae9c-81e032d773e9'),
	(41, NULL, '8fd3eeef-525e-4ecb-be14-f91178abb51f', 'draw_left', '{"reason": "left"}', '2026-11-20 20:11:07.678724+00', 'bbcb5061-59c3-49f7-ae9c-81e032d773e9'),
	(42, NULL, '3ffb683a-dbec-4d0c-b1cc-0f91dffd5de0', 'draw_closed', '{"reason": "left"}', '2026-11-20 20:12:16.189929+00', 'bbcb5061-59c3-49f7-ae9c-81e032d773e9'),
	(43, NULL, 'c6ac6936-2dfe-4cf6-89bc-6dc05c5ac8b6', 'draw_created', '{"name": "Rodzina2"}', '2026-11-20 20:12:53.993467+00', '8a9ced03-b4b9-471e-a330-0c86b55af263'),
	(44, NULL, '3ffb683a-dbec-4d0c-b1cc-0f91dffd5de0', 'draw_joined', '{}', '2026-11-20 20:13:19.327468+00', '8a9ced03-b4b9-471e-a330-0c86b55af263'),
	(45, NULL, '8fd3eeef-525e-4ecb-be14-f91178abb51f', 'draw_joined', '{}', '2026-11-20 20:13:43.88256+00', '8a9ced03-b4b9-471e-a330-0c86b55af263'),
	(46, 'f6af9b0c-95fa-4e53-81a7-3643af533e98', 'c6ac6936-2dfe-4cf6-89bc-6dc05c5ac8b6', 'lottery_started', '{"participants": 3}', '2026-11-20 20:14:09.232033+00', '8a9ced03-b4b9-471e-a330-0c86b55af263'),
	(47, 'f6af9b0c-95fa-4e53-81a7-3643af533e98', 'c6ac6936-2dfe-4cf6-89bc-6dc05c5ac8b6', 'lottery_cancelled', '{"reason": "draw_closed"}', '2026-11-20 20:15:24.458725+00', '8a9ced03-b4b9-471e-a330-0c86b55af263'),
	(48, NULL, 'c6ac6936-2dfe-4cf6-89bc-6dc05c5ac8b6', 'draw_closed', '{"reason": "account_deleted"}', '2026-11-20 20:15:24.458725+00', '8a9ced03-b4b9-471e-a330-0c86b55af263'),
	(49, NULL, 'c6ac6936-2dfe-4cf6-89bc-6dc05c5ac8b6', 'account_deleted', '{"was_master": true}', '2026-11-20 20:15:24.458725+00', NULL),
	(50, NULL, '8fd3eeef-525e-4ecb-be14-f91178abb51f', 'account_deleted', '{"was_master": false}', '2026-11-20 20:16:00.650064+00', NULL),
	(51, NULL, '3ffb683a-dbec-4d0c-b1cc-0f91dffd5de0', 'draw_created', '{"name": "Prezenty świąteczne"}', '2026-11-20 20:36:17.49741+00', '4ce4c40b-9587-48fd-a391-cc621b15c402'),
	(52, NULL, 'c08837e8-f512-4981-bb5e-6ad3d557daa1', 'user_registered', '{}', '2026-11-21 17:20:51.253719+00', NULL),
	(53, NULL, 'c08837e8-f512-4981-bb5e-6ad3d557daa1', 'draw_joined', '{}', '2026-11-21 17:21:12.069397+00', '4ce4c40b-9587-48fd-a391-cc621b15c402'),
	(54, NULL, 'dd1b337b-2655-438b-a4d3-4f23383d022d', 'user_registered', '{}', '2026-11-21 22:53:58.648347+00', NULL),
	(55, NULL, 'dd1b337b-2655-438b-a4d3-4f23383d022d', 'draw_joined', '{}', '2026-11-21 22:54:21.918356+00', '4ce4c40b-9587-48fd-a391-cc621b15c402'),
	(56, NULL, 'f785f46b-9eb6-4365-9f67-4a1065bfedb5', 'user_registered', '{}', '2026-11-22 13:54:49.560772+00', NULL),
	(57, NULL, 'f785f46b-9eb6-4365-9f67-4a1065bfedb5', 'draw_joined', '{}', '2026-11-22 13:55:07.237436+00', '4ce4c40b-9587-48fd-a391-cc621b15c402'),
	(58, '8c1a5283-9dca-495d-aa0a-735a7d7c02d3', '3ffb683a-dbec-4d0c-b1cc-0f91dffd5de0', 'lottery_started', '{"participants": 4}', '2026-11-22 17:23:33.764668+00', '4ce4c40b-9587-48fd-a391-cc621b15c402'),
	(59, '8c1a5283-9dca-495d-aa0a-735a7d7c02d3', '3ffb683a-dbec-4d0c-b1cc-0f91dffd5de0', 'result_email_sent', '{}', '2026-11-22 17:25:47.071059+00', '4ce4c40b-9587-48fd-a391-cc621b15c402'),
	(60, '8c1a5283-9dca-495d-aa0a-735a7d7c02d3', 'f785f46b-9eb6-4365-9f67-4a1065bfedb5', 'result_email_sent', '{}', '2026-11-24 04:43:27.611116+00', '4ce4c40b-9587-48fd-a391-cc621b15c402'),
	(61, '8c1a5283-9dca-495d-aa0a-735a7d7c02d3', 'c08837e8-f512-4981-bb5e-6ad3d557daa1', 'result_email_sent', '{}', '2026-11-24 22:06:59.927047+00', '4ce4c40b-9587-48fd-a391-cc621b15c402');


--
-- Data for Name: lottery_results; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."lottery_results" ("lottery_id", "giver_id", "receiver_id") VALUES
	('63c221ac-d0ef-429f-a276-bfa605dcbf25', '3ffb683a-dbec-4d0c-b1cc-0f91dffd5de0', 'c6ac6936-2dfe-4cf6-89bc-6dc05c5ac8b6'),
	('63c221ac-d0ef-429f-a276-bfa605dcbf25', 'c6ac6936-2dfe-4cf6-89bc-6dc05c5ac8b6', '8fd3eeef-525e-4ecb-be14-f91178abb51f'),
	('63c221ac-d0ef-429f-a276-bfa605dcbf25', '8fd3eeef-525e-4ecb-be14-f91178abb51f', '3ffb683a-dbec-4d0c-b1cc-0f91dffd5de0'),
	('f6af9b0c-95fa-4e53-81a7-3643af533e98', 'c6ac6936-2dfe-4cf6-89bc-6dc05c5ac8b6', '8fd3eeef-525e-4ecb-be14-f91178abb51f'),
	('f6af9b0c-95fa-4e53-81a7-3643af533e98', '3ffb683a-dbec-4d0c-b1cc-0f91dffd5de0', 'c6ac6936-2dfe-4cf6-89bc-6dc05c5ac8b6'),
	('f6af9b0c-95fa-4e53-81a7-3643af533e98', '8fd3eeef-525e-4ecb-be14-f91178abb51f', '3ffb683a-dbec-4d0c-b1cc-0f91dffd5de0'),
	('8c1a5283-9dca-495d-aa0a-735a7d7c02d3', '3ffb683a-dbec-4d0c-b1cc-0f91dffd5de0', 'f785f46b-9eb6-4365-9f67-4a1065bfedb5'),
	('8c1a5283-9dca-495d-aa0a-735a7d7c02d3', 'c08837e8-f512-4981-bb5e-6ad3d557daa1', 'dd1b337b-2655-438b-a4d3-4f23383d022d'),
	('8c1a5283-9dca-495d-aa0a-735a7d7c02d3', 'dd1b337b-2655-438b-a4d3-4f23383d022d', 'c08837e8-f512-4981-bb5e-6ad3d557daa1'),
	('8c1a5283-9dca-495d-aa0a-735a7d7c02d3', 'f785f46b-9eb6-4365-9f67-4a1065bfedb5', '3ffb683a-dbec-4d0c-b1cc-0f91dffd5de0');


--
-- Data for Name: buckets; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--



--
-- Data for Name: bucket_lifecycle_states; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--



--
-- Data for Name: buckets_analytics; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--



--
-- Data for Name: buckets_vectors; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--



--
-- Data for Name: lifecycle_abandoned_artifacts; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--



--
-- Data for Name: objects; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--



--
-- Data for Name: s3_multipart_uploads; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--



--
-- Data for Name: s3_multipart_uploads_parts; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--



--
-- Data for Name: vector_indexes; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--



--
-- Name: refresh_tokens_id_seq; Type: SEQUENCE SET; Schema: auth; Owner: supabase_auth_admin
--

SELECT pg_catalog.setval('"auth"."refresh_tokens_id_seq"', 66, true);


--
-- Name: lottery_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('"public"."lottery_logs_id_seq"', 61, true);


--
-- PostgreSQL database dump complete
--

-- \unrestrict 6bv5cpfJrNlG2qYjgpU9gMIC2vhpLM2HjDAz0PgEXbmLFMgyc1bJEsD2jRFVh48

RESET ALL;
