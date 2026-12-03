SET session_replication_role = replica;

--
-- PostgreSQL database dump
--

-- \restrict LMiasgwe0xEpw9ZXZLc7MK2mJLDAzXEr1KJKNfytXEMEdU022EfnrsPFUh7jJad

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

INSERT INTO "auth"."flow_state" ("id", "user_id", "auth_code", "code_challenge_method", "code_challenge", "provider_type", "provider_access_token", "provider_refresh_token", "created_at", "updated_at", "authentication_method", "auth_code_issued_at", "invite_token", "referrer", "oauth_client_state_id", "linking_target_id", "email_optional") VALUES
	('602aadff-fb59-44c3-af43-c45b8f2982bf', NULL, 'c4fbd8fa-808d-4135-80a7-bc4a015acdfe', 's256', 'lISF9JMhwNLHSkPnrdGfaiINVNnic4VkBBVg7UyLh_4', 'google', '', '', '2026-07-17 05:50:38.193925+00', '2026-07-17 05:50:38.193925+00', 'oauth', NULL, NULL, 'http://localhost:3000', NULL, NULL, false),
	('8da31a6d-aa1c-46b6-9020-f37c73c2b9fb', NULL, '7cbd2bf2-d905-49a7-891a-3ae7e9132236', 's256', 'l2InBwtOKN4CRD2i7yAWBuqbwUw1GQ69x69Fj4PeG2I', 'google', '', '', '2026-07-17 05:51:22.811388+00', '2026-07-17 05:51:22.811388+00', 'oauth', NULL, NULL, 'http://localhost:3000', NULL, NULL, false),
	('9d71c664-1ce8-4382-a40d-adb7fa76f177', NULL, '804cd2e8-e34a-41da-92cc-934fe6a051cf', 's256', 'lmUjmK8V26yOzalP4NMPCPY3G4MzSMGzC-Qjvodx9TI', 'google', '', '', '2026-07-17 05:52:14.918397+00', '2026-07-17 05:52:14.918397+00', 'oauth', NULL, NULL, 'http://localhost:3000', NULL, NULL, false),
	('f79106d8-f6d1-4adc-b9eb-dd864076d280', NULL, 'd6945d5d-9bfd-40ec-a28e-8a0b3a07d86e', 's256', 'm7-EaHLqQ2ur1UIINf-R22pVFvKMdCOxUQKzgigvj88', 'google', '', '', '2026-07-17 05:59:55.399232+00', '2026-07-17 05:59:55.399232+00', 'oauth', NULL, NULL, 'http://localhost:3000', NULL, NULL, false),
	('f3e09411-9d64-4517-9ab7-5d9b5890d8c3', NULL, 'f04321dc-81ff-4bdb-ad17-567842e3e516', 's256', 'fy4xWNJo4CoHQh6Q7nWI6xnsHCsg5g_BvndL-KOs3js', 'google', '', '', '2026-07-17 06:12:45.917965+00', '2026-07-17 06:12:45.917965+00', 'oauth', NULL, NULL, 'http://localhost:3000', NULL, NULL, false),
	('48119ad3-9ec3-4751-b3ce-58a64386976b', NULL, 'c1d245e9-0ba7-405a-b1fb-396eaa2a893b', 's256', '96vYWMMWOkdZyeMO4Bkl9-J-fQp8dtLVtp8qjOtbqNM', 'google', '', '', '2026-07-17 06:14:31.430484+00', '2026-07-17 06:14:31.430484+00', 'oauth', NULL, NULL, 'http://localhost:3000', NULL, NULL, false),
	('dfcc5fa5-bf77-4fda-95d6-68df68ef2b72', NULL, 'b3b94882-b2e1-4e24-a603-62615acac89c', 's256', 'b6uKuH6_Z5SafrDxQxV2rjSD0I9yL4ZhUP4jUSJf15M', 'google', '', '', '2026-07-17 06:19:21.852912+00', '2026-07-17 06:19:21.852912+00', 'oauth', NULL, NULL, 'http://localhost:3000', NULL, NULL, false),
	('86dc93a2-b990-4ddc-9db2-fa9c9130ae51', NULL, 'fc6c0874-97b5-489d-994a-f8875221ea08', 's256', 'BkaVgxLLpM5hbmHucNAgclFx6vy63o9aJ-Agzgz1BmY', 'google', '', '', '2026-07-17 06:26:17.897795+00', '2026-07-17 06:26:17.897795+00', 'oauth', NULL, NULL, 'http://localhost:3000', NULL, NULL, false),
	('3584db2f-b35c-4104-b859-d8c7ca586d8c', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', 'c0a8177c-5178-4360-ab8f-6ea6ff0691de', 's256', 'M-t85iC1uVJyMQtdUgwtJTLLOeD7Hq2u5P2HV33GfYc', 'recovery', '', '', '2026-09-24 11:10:54.33016+00', '2026-09-24 11:10:54.33016+00', 'recovery', NULL, NULL, NULL, NULL, NULL, false),
	('29437c30-e6c3-4787-b76c-0d79bd72ca05', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', '975373fd-03aa-40ad-a85b-3d7bd2468d0e', 's256', 'EFx36-gJ0y7-g3CJ_WDF4gwSfXmky4dvu1LWm6GwaE8', 'recovery', '', '', '2026-09-24 11:14:59.933249+00', '2026-09-24 11:14:59.933249+00', 'recovery', NULL, NULL, NULL, NULL, NULL, false),
	('e2083268-7865-4a13-8ce6-f9b21c4f5635', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', '25afd98f-b0a4-4650-b4fe-7b63c13a99d0', 's256', '7K7DeC1CxEBMjoVEB5toB9J_2EdDkW-vxJOxsTwGUPU', 'recovery', '', '', '2026-09-24 11:19:49.66731+00', '2026-09-24 11:19:49.66731+00', 'recovery', NULL, NULL, NULL, NULL, NULL, false),
	('ad34b2f4-6d87-424a-83b5-ec3430c826ea', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', '0cc2adfa-ff42-4b91-893a-a20a8f2c69ff', 's256', 'H0fHw8T9V_jdUz7CC_OxHkWA8KtejR7cSFH9T9-jQ8c', 'recovery', '', '', '2026-09-24 11:21:36.422275+00', '2026-09-24 11:21:36.422275+00', 'recovery', NULL, NULL, NULL, NULL, NULL, false),
	('38dd7dbc-133f-4659-a9d2-24a65530e952', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', 'd0541ffe-7da7-4584-9ab9-05dd466ec9df', 's256', '8Mcf31hhwckniz0L9oqLevyfkuoj1XMVXywIcl_tP20', 'recovery', '', '', '2026-09-24 11:26:04.662044+00', '2026-09-24 11:26:04.662044+00', 'recovery', NULL, NULL, NULL, NULL, NULL, false),
	('f5e741fa-5bc5-4dac-af1d-145afaa018d0', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', '8d56e386-b03a-4c2f-96a7-fa927794c8a5', 's256', '0xcmjVkprFcAwwCQ5WmN1FNNvVONaJROnu6bS7LnUVU', 'recovery', '', '', '2026-09-24 11:33:50.19856+00', '2026-09-24 11:33:50.19856+00', 'recovery', NULL, NULL, NULL, NULL, NULL, false),
	('ac991647-f939-4e98-9cf8-b2ae709e09fb', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', '24aa5357-3456-43cd-a4dd-93544aaa734c', 's256', 'h49hwQ43V_Vel_9rWjvJG-Wdt2RcNK4cPJON1iq-2mw', 'recovery', '', '', '2026-09-24 11:34:19.21485+00', '2026-09-24 11:35:49.189975+00', 'recovery', '2026-09-24 11:35:49.189924+00', NULL, NULL, NULL, NULL, false),
	('84d78357-66cd-4e83-8921-ceb7ef95af9a', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', '2d84c1d3-ecf5-48d6-a3b3-49d66a877875', 's256', 'TZhyo7eaQwz5umabJ0kCs1a_SmrZAHfDxOCGNd2vRYw', 'recovery', '', '', '2026-09-24 11:40:56.417715+00', '2026-09-24 11:40:56.417715+00', 'recovery', NULL, NULL, NULL, NULL, NULL, false),
	('33a3efee-426f-45bd-b4d1-a10fd52216dc', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', 'b3206002-05a9-4432-b347-d33115f2ca05', 's256', 'HIvj3-CIoA3BFZHAwGhat3hWtH7UjgDZsKrvOyA4rcA', 'recovery', '', '', '2026-09-24 11:41:12.12602+00', '2026-09-24 11:41:12.12602+00', 'recovery', NULL, NULL, NULL, NULL, NULL, false),
	('5752d96c-ade8-4bbf-9099-db422658dc19', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', 'b7b8b715-e4cb-43d9-8b07-f1c45df4e607', 's256', 'R5zYpZGWiyNxidAcRV9SoQ--3DarAF0b0Qta_fTIrYE', 'recovery', '', '', '2026-09-24 11:44:36.700521+00', '2026-09-24 11:44:36.700521+00', 'recovery', NULL, NULL, NULL, NULL, NULL, false),
	('031da8f3-7669-44b8-89db-2604177c76a8', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', 'b90069aa-336b-4ddd-a80c-3019026f90b8', 's256', '-nVEU4t4mJ_Qr-MilVFMxhWvi2Dv3-auwdWEQJ8O3XU', 'recovery', '', '', '2026-09-24 12:18:42.439061+00', '2026-09-24 12:18:42.439061+00', 'recovery', NULL, NULL, NULL, NULL, NULL, false),
	('62b71a31-8e10-4b06-a514-407d2f9925f5', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', 'd2b3073c-935e-424c-bfa2-50d9ddd5774b', 's256', 'Y-Mp_fQlhUXyeZfN5-po9nT3-rhy88UoQLd0wFA7RJk', 'recovery', '', '', '2026-09-24 12:28:01.03757+00', '2026-09-24 12:28:01.03757+00', 'recovery', NULL, NULL, NULL, NULL, NULL, false),
	('f93b65a3-66fc-440d-89a0-d90cad607f72', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', 'b46c2182-b499-434d-bc7b-8c0de38dba49', 's256', 'X8PlIenvTq76Lmw6JjPql8aBLmK_tJSmDFGCb3GIcdg', 'recovery', '', '', '2026-09-24 12:30:33.56743+00', '2026-09-24 12:30:33.56743+00', 'recovery', NULL, NULL, NULL, NULL, NULL, false);


--
-- Data for Name: users; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

INSERT INTO "auth"."users" ("instance_id", "id", "aud", "role", "email", "encrypted_password", "email_confirmed_at", "invited_at", "confirmation_token", "confirmation_sent_at", "recovery_token", "recovery_sent_at", "email_change_token_new", "email_change", "email_change_sent_at", "last_sign_in_at", "raw_app_meta_data", "raw_user_meta_data", "is_super_admin", "created_at", "updated_at", "phone", "phone_confirmed_at", "phone_change", "phone_change_token", "phone_change_sent_at", "email_change_token_current", "email_change_confirm_status", "banned_until", "reauthentication_token", "reauthentication_sent_at", "is_sso_user", "deleted_at", "is_anonymous") VALUES
	('00000000-0000-0000-0000-000000000000', '43258ae6-597b-4ddd-9e62-8139f40273c9', 'authenticated', 'authenticated', 'test4wielabs2@gmail.com', NULL, '2026-08-11 04:39:10.721903+00', NULL, '', NULL, '', NULL, '', '', NULL, '2026-11-16 07:52:22.081748+00', '{"provider": "google", "providers": ["google"]}', '{"iss": "https://accounts.google.com", "sub": "100789301036495148640", "name": "test 123", "email": "test4wielabs2@gmail.com", "picture": "https://lh3.googleusercontent.com/a/ACg8ocLnh-TJPMZ6lN13rOIt9EHhepcq88l7OPTvGCiGTz7oBnxDCQ=s96-c", "full_name": "test 123", "avatar_url": "https://lh3.googleusercontent.com/a/ACg8ocLnh-TJPMZ6lN13rOIt9EHhepcq88l7OPTvGCiGTz7oBnxDCQ=s96-c", "provider_id": "100789301036495148640", "email_verified": true, "phone_verified": false}', NULL, '2026-08-11 04:39:10.667751+00', '2026-11-16 07:52:22.108205+00', NULL, NULL, '', '', NULL, '', 0, NULL, '', NULL, false, NULL, false),
	('00000000-0000-0000-0000-000000000000', 'a92cba64-e500-4cf9-a978-c0f3eba59ef3', 'authenticated', 'authenticated', 'test4wielabs@gmail.com', NULL, '2026-08-12 07:03:42.777395+00', NULL, '', NULL, '', NULL, '', '', NULL, '2026-11-16 07:52:48.070891+00', '{"provider": "google", "providers": ["google"]}', '{"iss": "https://accounts.google.com", "sub": "105913333108520060791", "name": "Test 123", "email": "test4wielabs@gmail.com", "picture": "https://lh3.googleusercontent.com/a/ACg8ocK8kLXeQmVgOaj0fAVc68BwJmzYLiJ06g6bB5yYTlDQ_gANig=s96-c", "full_name": "Test 123", "avatar_url": "https://lh3.googleusercontent.com/a/ACg8ocK8kLXeQmVgOaj0fAVc68BwJmzYLiJ06g6bB5yYTlDQ_gANig=s96-c", "provider_id": "105913333108520060791", "email_verified": true, "phone_verified": false}', NULL, '2026-08-12 07:03:42.714718+00', '2026-11-16 07:52:48.073068+00', NULL, NULL, '', '', NULL, '', 0, NULL, '', NULL, false, NULL, false),
	('00000000-0000-0000-0000-000000000000', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', 'authenticated', 'authenticated', 'housieconnect@gmail.com', NULL, '2026-07-30 10:48:08.014329+00', NULL, '', NULL, '', NULL, '', '', NULL, '2026-07-30 10:48:08.019087+00', '{"provider": "google", "providers": ["google"]}', '{"iss": "https://accounts.google.com", "sub": "101985369556302483167", "name": "housie housie", "email": "housieconnect@gmail.com", "picture": "https://lh3.googleusercontent.com/a/ACg8ocJxuaVBlC92xJsR5FpPK5hOkeTaUqFinD3OPl4pvu-QCIX_kw=s96-c", "full_name": "housie housie", "avatar_url": "https://lh3.googleusercontent.com/a/ACg8ocJxuaVBlC92xJsR5FpPK5hOkeTaUqFinD3OPl4pvu-QCIX_kw=s96-c", "provider_id": "101985369556302483167", "email_verified": true, "phone_verified": false}', NULL, '2026-07-30 10:48:07.981812+00', '2026-08-11 11:50:27.593643+00', NULL, NULL, '', '', NULL, '', 0, NULL, '', NULL, false, NULL, false),
	('00000000-0000-0000-0000-000000000000', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', 'authenticated', 'authenticated', 'test123457123@gmail.com', NULL, '2026-07-17 07:38:09.128088+00', NULL, '', NULL, 'pkce_16bf3f49d99c3ff4f4bf5506c74735e79bf0f26b5322b7fe1bef7a6a', '2026-09-24 11:44:36.719711+00', '', '', NULL, '2026-10-12 07:25:13.042548+00', '{"provider": "google", "providers": ["google"]}', '{"iss": "https://accounts.google.com", "sub": "115267938382754590701", "name": "test123 123", "email": "test123457123@gmail.com", "picture": "https://lh3.googleusercontent.com/a/ACg8ocJ0u8SyTr1euftvVKq8T3qNoiFeHCbiVa0k7q1B-a20TO9VHg=s96-c", "full_name": "test123 123", "avatar_url": "https://lh3.googleusercontent.com/a/ACg8ocJ0u8SyTr1euftvVKq8T3qNoiFeHCbiVa0k7q1B-a20TO9VHg=s96-c", "provider_id": "115267938382754590701", "email_verified": true, "phone_verified": false}', NULL, '2026-07-17 07:38:09.111627+00', '2026-10-12 07:25:13.053119+00', NULL, NULL, '', '', NULL, '', 0, NULL, '', NULL, false, NULL, false),
	('00000000-0000-0000-0000-000000000000', 'e1b0785d-1788-4629-97de-19a5faa756f3', 'authenticated', 'authenticated', 'card.game.support@gmail.com', NULL, '2026-08-14 06:52:38.138253+00', NULL, '', NULL, '', NULL, '', '', NULL, '2026-08-14 06:52:38.152323+00', '{"provider": "google", "providers": ["google"]}', '{"iss": "https://accounts.google.com", "sub": "111462639477492842132", "name": "tester", "email": "card.game.support@gmail.com", "picture": "https://lh3.googleusercontent.com/a/ACg8ocLT-QEKLqiwqGRAtR8NCLSfa9oSxfv27e_gL6OFoVqdN_DtSQ=s96-c", "full_name": "tester", "avatar_url": "https://lh3.googleusercontent.com/a/ACg8ocLT-QEKLqiwqGRAtR8NCLSfa9oSxfv27e_gL6OFoVqdN_DtSQ=s96-c", "provider_id": "111462639477492842132", "email_verified": true, "phone_verified": false}', NULL, '2026-08-14 06:52:38.078823+00', '2026-08-14 07:54:21.105416+00', NULL, NULL, '', '', NULL, '', 0, NULL, '', NULL, false, NULL, false),
	('00000000-0000-0000-0000-000000000000', 'b711de9f-5066-4e0d-b4b4-7ca48d3a17cf', 'authenticated', 'authenticated', 'housietambola1000@gmail.com', NULL, '2026-08-13 05:33:52.809483+00', NULL, '', NULL, '', NULL, '', '', NULL, '2026-08-13 05:33:52.821406+00', '{"provider": "google", "providers": ["google"]}', '{"iss": "https://accounts.google.com", "sub": "104455649161468523037", "name": "housie tambola", "email": "housietambola1000@gmail.com", "picture": "https://lh3.googleusercontent.com/a/ACg8ocLsBXIxZN7SwkfMYYvR_yzOO7oldmasD8toc4X8oUxbq2N37g=s96-c", "full_name": "housie tambola", "avatar_url": "https://lh3.googleusercontent.com/a/ACg8ocLsBXIxZN7SwkfMYYvR_yzOO7oldmasD8toc4X8oUxbq2N37g=s96-c", "provider_id": "104455649161468523037", "email_verified": true, "phone_verified": false}', NULL, '2026-08-13 05:33:52.744929+00', '2026-08-13 13:34:27.719081+00', NULL, NULL, '', '', NULL, '', 0, NULL, '', NULL, false, NULL, false),
	('00000000-0000-0000-0000-000000000000', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', 'authenticated', 'authenticated', 'cardgame.review@gmail.com', NULL, '2026-10-05 07:55:35.258123+00', NULL, '', NULL, '', NULL, '', '', NULL, '2026-10-05 07:55:35.263081+00', '{"provider": "google", "providers": ["google"]}', '{"iss": "https://accounts.google.com", "sub": "101086668091497937094", "name": "tester review", "email": "cardgame.review@gmail.com", "picture": "https://lh3.googleusercontent.com/a/ACg8ocLLdo3Ne7oPBUvfq5jTB0VJiQpauNdPyJj0uJpF4youWbS4hA=s96-c", "full_name": "tester review", "avatar_url": "https://lh3.googleusercontent.com/a/ACg8ocLLdo3Ne7oPBUvfq5jTB0VJiQpauNdPyJj0uJpF4youWbS4hA=s96-c", "provider_id": "101086668091497937094", "email_verified": true, "phone_verified": false}', NULL, '2026-10-05 07:55:35.222144+00', '2026-10-12 07:00:04.6574+00', NULL, NULL, '', '', NULL, '', 0, NULL, '', NULL, false, NULL, false),
	('00000000-0000-0000-0000-000000000000', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', 'authenticated', 'authenticated', 'test@gmail.com', '$2a$10$JG.mmQE8VV2djiDY.9JqzemnE8Z9bvBY8v/Ie5alqvpz6wBAqebeu', '2026-09-23 08:14:54.46029+00', NULL, '', NULL, '', NULL, '', '', NULL, '2026-10-12 09:16:58.203342+00', '{"provider": "email", "providers": ["email"]}', '{"sub": "cf37ab71-3dc4-44c3-ab9a-812c049074ad", "email": "test@gmail.com", "email_verified": true, "phone_verified": false}', NULL, '2026-09-23 08:14:54.433285+00', '2026-10-12 13:14:54.752811+00', NULL, NULL, '', '', NULL, '', 0, NULL, '', NULL, false, NULL, false);


--
-- Data for Name: identities; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

INSERT INTO "auth"."identities" ("provider_id", "user_id", "identity_data", "provider", "last_sign_in_at", "created_at", "updated_at", "id") VALUES
	('101985369556302483167', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', '{"iss": "https://accounts.google.com", "sub": "101985369556302483167", "name": "housie housie", "email": "housieconnect@gmail.com", "picture": "https://lh3.googleusercontent.com/a/ACg8ocJxuaVBlC92xJsR5FpPK5hOkeTaUqFinD3OPl4pvu-QCIX_kw=s96-c", "full_name": "housie housie", "avatar_url": "https://lh3.googleusercontent.com/a/ACg8ocJxuaVBlC92xJsR5FpPK5hOkeTaUqFinD3OPl4pvu-QCIX_kw=s96-c", "provider_id": "101985369556302483167", "email_verified": true, "phone_verified": false}', 'google', '2026-07-30 10:48:08.007711+00', '2026-07-30 10:48:08.007768+00', '2026-07-30 10:48:08.007768+00', '6541d8f4-c648-4903-9d84-dad467a8e97b'),
	('104455649161468523037', 'b711de9f-5066-4e0d-b4b4-7ca48d3a17cf', '{"iss": "https://accounts.google.com", "sub": "104455649161468523037", "name": "housie tambola", "email": "housietambola1000@gmail.com", "picture": "https://lh3.googleusercontent.com/a/ACg8ocLsBXIxZN7SwkfMYYvR_yzOO7oldmasD8toc4X8oUxbq2N37g=s96-c", "full_name": "housie tambola", "avatar_url": "https://lh3.googleusercontent.com/a/ACg8ocLsBXIxZN7SwkfMYYvR_yzOO7oldmasD8toc4X8oUxbq2N37g=s96-c", "provider_id": "104455649161468523037", "email_verified": true, "phone_verified": false}', 'google', '2026-08-13 05:33:52.799168+00', '2026-08-13 05:33:52.799235+00', '2026-08-13 05:33:52.799235+00', 'ff01fdf7-3fd5-4f65-aa1f-d1b59e7ba357'),
	('115267938382754590701', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', '{"iss": "https://accounts.google.com", "sub": "115267938382754590701", "name": "test123 123", "email": "test123457123@gmail.com", "picture": "https://lh3.googleusercontent.com/a/ACg8ocJ0u8SyTr1euftvVKq8T3qNoiFeHCbiVa0k7q1B-a20TO9VHg=s96-c", "full_name": "test123 123", "avatar_url": "https://lh3.googleusercontent.com/a/ACg8ocJ0u8SyTr1euftvVKq8T3qNoiFeHCbiVa0k7q1B-a20TO9VHg=s96-c", "provider_id": "115267938382754590701", "email_verified": true, "phone_verified": false}', 'google', '2026-07-17 07:38:09.124497+00', '2026-07-17 07:38:09.124546+00', '2026-10-12 07:25:13.030647+00', '8369c351-7a5d-4b14-b36f-a8d355ee7c76'),
	('111462639477492842132', 'e1b0785d-1788-4629-97de-19a5faa756f3', '{"iss": "https://accounts.google.com", "sub": "111462639477492842132", "name": "tester", "email": "card.game.support@gmail.com", "picture": "https://lh3.googleusercontent.com/a/ACg8ocLT-QEKLqiwqGRAtR8NCLSfa9oSxfv27e_gL6OFoVqdN_DtSQ=s96-c", "full_name": "tester", "avatar_url": "https://lh3.googleusercontent.com/a/ACg8ocLT-QEKLqiwqGRAtR8NCLSfa9oSxfv27e_gL6OFoVqdN_DtSQ=s96-c", "provider_id": "111462639477492842132", "email_verified": true, "phone_verified": false}', 'google', '2026-08-14 06:52:38.127876+00', '2026-08-14 06:52:38.127928+00', '2026-08-14 06:52:38.127928+00', 'a39c40a4-18ad-49ff-ae73-7ed15488154b'),
	('cf37ab71-3dc4-44c3-ab9a-812c049074ad', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', '{"sub": "cf37ab71-3dc4-44c3-ab9a-812c049074ad", "email": "test@gmail.com", "email_verified": false, "phone_verified": false}', 'email', '2026-09-23 08:14:54.454805+00', '2026-09-23 08:14:54.454875+00', '2026-09-23 08:14:54.454875+00', 'b592113e-e3bd-471c-a7cb-4b40c4a9f4ba'),
	('101086668091497937094', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', '{"iss": "https://accounts.google.com", "sub": "101086668091497937094", "name": "tester review", "email": "cardgame.review@gmail.com", "picture": "https://lh3.googleusercontent.com/a/ACg8ocLLdo3Ne7oPBUvfq5jTB0VJiQpauNdPyJj0uJpF4youWbS4hA=s96-c", "full_name": "tester review", "avatar_url": "https://lh3.googleusercontent.com/a/ACg8ocLLdo3Ne7oPBUvfq5jTB0VJiQpauNdPyJj0uJpF4youWbS4hA=s96-c", "provider_id": "101086668091497937094", "email_verified": true, "phone_verified": false}', 'google', '2026-10-05 07:55:35.251376+00', '2026-10-05 07:55:35.251459+00', '2026-10-05 07:55:35.251459+00', '476301bd-342b-4857-8a48-2c80a109e66a'),
	('100789301036495148640', '43258ae6-597b-4ddd-9e62-8139f40273c9', '{"iss": "https://accounts.google.com", "sub": "100789301036495148640", "name": "test 123", "email": "test4wielabs2@gmail.com", "picture": "https://lh3.googleusercontent.com/a/ACg8ocLnh-TJPMZ6lN13rOIt9EHhepcq88l7OPTvGCiGTz7oBnxDCQ=s96-c", "full_name": "test 123", "avatar_url": "https://lh3.googleusercontent.com/a/ACg8ocLnh-TJPMZ6lN13rOIt9EHhepcq88l7OPTvGCiGTz7oBnxDCQ=s96-c", "provider_id": "100789301036495148640", "email_verified": true, "phone_verified": false}', 'google', '2026-08-11 04:39:10.710393+00', '2026-08-11 04:39:10.710443+00', '2026-11-16 07:52:22.059583+00', '7ff4427e-4153-4a1b-8d92-4756785e13aa'),
	('105913333108520060791', 'a92cba64-e500-4cf9-a978-c0f3eba59ef3', '{"iss": "https://accounts.google.com", "sub": "105913333108520060791", "name": "Test 123", "email": "test4wielabs@gmail.com", "picture": "https://lh3.googleusercontent.com/a/ACg8ocK8kLXeQmVgOaj0fAVc68BwJmzYLiJ06g6bB5yYTlDQ_gANig=s96-c", "full_name": "Test 123", "avatar_url": "https://lh3.googleusercontent.com/a/ACg8ocK8kLXeQmVgOaj0fAVc68BwJmzYLiJ06g6bB5yYTlDQ_gANig=s96-c", "provider_id": "105913333108520060791", "email_verified": true, "phone_verified": false}', 'google', '2026-08-12 07:03:42.762589+00', '2026-08-12 07:03:42.762643+00', '2026-11-16 07:52:48.066735+00', 'de1e6e6a-a810-4664-919f-b7f390c93de5');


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
	('41756a41-62da-449f-8f8c-71443dca7566', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', '2026-10-12 08:59:36.50038+00', '2026-10-12 08:59:36.50038+00', NULL, 'aal1', NULL, NULL, 'Dart/3.13 (dart:io)', '49.43.223.173', NULL, NULL, NULL, NULL, NULL),
	('09483132-2987-419c-b827-f8323fc39989', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', '2026-10-12 09:13:20.054225+00', '2026-10-12 09:13:20.054225+00', NULL, 'aal1', NULL, NULL, 'Dart/3.13 (dart:io)', '49.43.223.173', NULL, NULL, NULL, NULL, NULL),
	('8073a497-4cde-4710-8dcc-d685716a6010', 'e1b0785d-1788-4629-97de-19a5faa756f3', '2026-08-14 06:52:38.154981+00', '2026-08-14 07:54:21.116926+00', NULL, 'aal1', NULL, '2026-08-14 07:54:21.116817', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/151.0.0.0 Safari/537.36', '49.43.223.221', NULL, NULL, NULL, NULL, NULL),
	('84df9429-b3f2-4826-be78-c3ebad21b6fd', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', '2026-10-12 09:16:58.203447+00', '2026-10-12 13:14:54.764947+00', NULL, 'aal1', NULL, '2026-10-12 13:14:54.764847', 'Dart/3.13 (dart:io)', '49.43.223.173', NULL, NULL, NULL, NULL, NULL),
	('28709066-26ed-4939-b68e-50478a86432a', '43258ae6-597b-4ddd-9e62-8139f40273c9', '2026-11-16 07:52:22.083192+00', '2026-11-16 07:52:22.083192+00', NULL, 'aal1', NULL, NULL, 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', '49.43.222.225', NULL, NULL, NULL, NULL, NULL),
	('ae39435a-3a37-4679-86b2-a3b09bbcfc55', 'a92cba64-e500-4cf9-a978-c0f3eba59ef3', '2026-11-16 07:52:48.070974+00', '2026-11-16 07:52:48.070974+00', NULL, 'aal1', NULL, NULL, 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10.15; rv:160.0) Gecko/20100101 Firefox/160.0', '49.43.222.225', NULL, NULL, NULL, NULL, NULL),
	('c978ccac-d140-451a-acde-a492b5230bf8', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', '2026-08-11 12:41:48.643824+00', '2026-08-14 13:04:33.158589+00', NULL, 'aal1', NULL, '2026-08-14 13:04:33.158474', 'Dart/3.11 (dart:io)', '49.43.223.221', NULL, NULL, NULL, NULL, NULL),
	('f7a30ab6-c1ec-46d2-a238-dbac73d2f04b', '43258ae6-597b-4ddd-9e62-8139f40273c9', '2026-08-14 07:16:52.63341+00', '2026-08-17 04:34:24.099893+00', NULL, 'aal1', NULL, '2026-08-17 04:34:24.099754', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10.15; rv:153.0) Gecko/20100101 Firefox/153.0', '49.43.223.221', NULL, NULL, NULL, NULL, NULL),
	('ce0a01f4-bc51-4237-95ad-1dc811781ad6', '43258ae6-597b-4ddd-9e62-8139f40273c9', '2026-08-11 04:39:10.737563+00', '2026-08-11 04:39:10.737563+00', NULL, 'aal1', NULL, NULL, 'Dart/3.11 (dart:io)', '49.43.221.120', NULL, NULL, NULL, NULL, NULL),
	('f62c2a6f-9aae-4b63-aa3b-0a20d46b04f0', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', '2026-08-05 06:05:22.23702+00', '2026-08-11 06:08:19.366305+00', NULL, 'aal1', NULL, '2026-08-11 06:08:19.366181', 'Dart/3.11 (dart:io)', '49.43.221.120', NULL, NULL, NULL, NULL, NULL),
	('b9eb7530-0827-4d5e-94c0-416704c06b3b', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', '2026-08-07 13:29:22.601767+00', '2026-08-11 08:40:41.894284+00', NULL, 'aal1', NULL, '2026-08-11 08:40:41.89416', 'Dart/3.11 (dart:io)', '49.43.221.120', NULL, NULL, NULL, NULL, NULL),
	('71196c6d-66cc-4119-b01c-18c6de5dde13', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', '2026-08-11 09:22:36.158565+00', '2026-08-11 11:21:34.603316+00', NULL, 'aal1', NULL, '2026-08-11 11:21:34.60321', 'Dart/3.11 (dart:io)', '49.43.221.120', NULL, NULL, NULL, NULL, NULL),
	('f7b23e21-e698-4f7b-9307-395361fb4a00', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', '2026-07-30 10:48:08.020228+00', '2026-08-11 11:50:27.605862+00', NULL, 'aal1', NULL, '2026-08-11 11:50:27.605707', 'Dart/3.11 (dart:io)', '49.43.221.120', NULL, NULL, NULL, NULL, NULL),
	('91de3131-3b26-4223-aa12-d06d8df36c11', 'a92cba64-e500-4cf9-a978-c0f3eba59ef3', '2026-08-12 07:03:42.793068+00', '2026-08-12 09:02:24.325593+00', NULL, 'aal1', NULL, '2026-08-12 09:02:24.325471', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/151.0.0.0 Safari/537.36', '49.43.222.152', NULL, NULL, NULL, NULL, NULL),
	('5741a13f-b297-4258-9040-d14e1d343b87', 'a92cba64-e500-4cf9-a978-c0f3eba59ef3', '2026-08-12 12:03:03.523152+00', '2026-08-12 13:02:30.29359+00', NULL, 'aal1', NULL, '2026-08-12 13:02:30.293462', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/151.0.0.0 Safari/537.36', '49.43.221.228', NULL, NULL, NULL, NULL, NULL),
	('07583a4a-3d11-4f44-bacc-91a99b967c7e', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', '2026-10-09 13:21:35.251328+00', '2026-10-09 13:21:35.251328+00', NULL, 'aal1', NULL, NULL, 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10.15; rv:157.0) Gecko/20100101 Firefox/157.0', '49.43.223.163', NULL, NULL, NULL, NULL, NULL),
	('ba7fdbae-f495-4d0f-95e9-e4a95da00358', '43258ae6-597b-4ddd-9e62-8139f40273c9', '2026-08-13 01:58:55.831492+00', '2026-10-11 13:18:58.283621+00', NULL, 'aal1', NULL, '2026-10-11 13:18:58.283515', 'Dart/3.11 (dart:io)', '49.43.223.173', NULL, NULL, NULL, NULL, NULL),
	('ad252aad-945e-4982-a957-51b18e47d562', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', '2026-08-11 12:36:01.880682+00', '2026-09-25 10:37:13.951384+00', NULL, 'aal1', NULL, '2026-09-25 10:37:13.951274', 'Dart/3.11 (dart:io)', '49.43.220.146', NULL, NULL, NULL, NULL, NULL),
	('e591dcff-f123-4425-a78c-58c1691884c7', '43258ae6-597b-4ddd-9e62-8139f40273c9', '2026-10-12 06:17:10.701029+00', '2026-10-12 06:17:10.701029+00', NULL, 'aal1', NULL, NULL, 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/154.0.0.0 Safari/537.36', '49.43.223.173', NULL, NULL, NULL, NULL, NULL),
	('c6a2fcab-dfc3-42f6-800e-b22e17628f0b', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', '2026-09-29 10:25:02.750195+00', '2026-09-30 13:13:13.372623+00', NULL, 'aal1', NULL, '2026-09-30 13:13:13.370886', 'Dart/3.13 (dart:io)', '49.43.220.58', NULL, NULL, NULL, NULL, NULL),
	('c3533dd9-9d34-439d-8200-c7732b1ebe26', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', '2026-10-05 07:55:35.265204+00', '2026-10-12 07:00:04.671022+00', NULL, 'aal1', NULL, '2026-10-12 07:00:04.670919', 'Dart/3.13 (dart:io)', '49.43.223.173', NULL, NULL, NULL, NULL, NULL),
	('c66cfe08-b100-485f-9f99-4e98687e336d', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', '2026-10-12 07:25:13.043836+00', '2026-10-12 07:25:13.043836+00', NULL, 'aal1', NULL, NULL, 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/154.0.0.0 Safari/537.36', '49.43.223.173', NULL, NULL, NULL, NULL, NULL),
	('213bf87c-bcba-40c0-b58b-683d2f54629d', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', '2026-10-12 08:29:27.593202+00', '2026-10-12 08:29:27.593202+00', NULL, 'aal1', NULL, NULL, 'Dart/3.13 (dart:io)', '49.43.223.173', NULL, NULL, NULL, NULL, NULL),
	('513012c0-19ec-4d7f-92b6-784347cfcb2e', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', '2026-10-12 08:31:39.396333+00', '2026-10-12 08:31:39.396333+00', NULL, 'aal1', NULL, NULL, 'Dart/3.13 (dart:io)', '49.43.223.173', NULL, NULL, NULL, NULL, NULL),
	('2ec10261-1c63-4787-b5e9-1d476323a7b2', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', '2026-10-12 08:32:14.238586+00', '2026-10-12 08:32:14.238586+00', NULL, 'aal1', NULL, NULL, 'Dart/3.13 (dart:io)', '49.43.223.173', NULL, NULL, NULL, NULL, NULL),
	('040483d0-4ccd-4c13-8a7a-2f861f1e46a1', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', '2026-10-12 08:32:29.841378+00', '2026-10-12 08:32:29.841378+00', NULL, 'aal1', NULL, NULL, 'Dart/3.13 (dart:io)', '49.43.223.173', NULL, NULL, NULL, NULL, NULL),
	('d80854ac-fd18-4a2b-b499-cffdee598d1b', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', '2026-10-12 08:40:14.536725+00', '2026-10-12 08:40:14.536725+00', NULL, 'aal1', NULL, NULL, 'Dart/3.13 (dart:io)', '49.43.223.173', NULL, NULL, NULL, NULL, NULL),
	('aea9c616-6caa-4647-b221-52e5421e0041', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', '2026-10-12 08:41:20.504395+00', '2026-10-12 08:41:20.504395+00', NULL, 'aal1', NULL, NULL, 'Dart/3.13 (dart:io)', '49.43.223.173', NULL, NULL, NULL, NULL, NULL),
	('49a0673c-6837-4e60-99a2-8d7346c0657e', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', '2026-10-12 08:43:10.753131+00', '2026-10-12 08:43:10.753131+00', NULL, 'aal1', NULL, NULL, 'Dart/3.13 (dart:io)', '49.43.223.173', NULL, NULL, NULL, NULL, NULL);


--
-- Data for Name: mfa_amr_claims; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

INSERT INTO "auth"."mfa_amr_claims" ("session_id", "created_at", "updated_at", "authentication_method", "id") VALUES
	('f7b23e21-e698-4f7b-9307-395361fb4a00', '2026-07-30 10:48:08.028364+00', '2026-07-30 10:48:08.028364+00', 'oauth', '3c8da931-5d4d-4ee2-b659-b0ab181b0954'),
	('f62c2a6f-9aae-4b63-aa3b-0a20d46b04f0', '2026-08-05 06:05:22.266126+00', '2026-08-05 06:05:22.266126+00', 'oauth', 'af36af76-980d-4f80-9493-8ee989340297'),
	('b9eb7530-0827-4d5e-94c0-416704c06b3b', '2026-08-07 13:29:22.64536+00', '2026-08-07 13:29:22.64536+00', 'oauth', '893ce7d3-57f6-47eb-b0fc-f842e17247fa'),
	('ce0a01f4-bc51-4237-95ad-1dc811781ad6', '2026-08-11 04:39:10.786521+00', '2026-08-11 04:39:10.786521+00', 'oauth', 'e91642c7-6532-48bc-afc6-78e759d3b6cc'),
	('71196c6d-66cc-4119-b01c-18c6de5dde13', '2026-08-11 09:22:36.180554+00', '2026-08-11 09:22:36.180554+00', 'oauth', '3b4f2c9c-89a8-4aeb-80ad-eef80ea23313'),
	('ad252aad-945e-4982-a957-51b18e47d562', '2026-08-11 12:36:01.919063+00', '2026-08-11 12:36:01.919063+00', 'oauth', 'a3cf8f95-a4e0-419b-a16a-457bbac6f913'),
	('c978ccac-d140-451a-acde-a492b5230bf8', '2026-08-11 12:41:48.654324+00', '2026-08-11 12:41:48.654324+00', 'oauth', '627e896f-e795-4bb3-b8ad-ec558a46ffbf'),
	('91de3131-3b26-4223-aa12-d06d8df36c11', '2026-08-12 07:03:42.836089+00', '2026-08-12 07:03:42.836089+00', 'oauth', '0928df2a-cd85-4111-b172-86905b55982c'),
	('5741a13f-b297-4258-9040-d14e1d343b87', '2026-08-12 12:03:03.542145+00', '2026-08-12 12:03:03.542145+00', 'oauth', 'cf4e6c6c-a8eb-4ed3-bf38-b90a8aa2aca2'),
	('ba7fdbae-f495-4d0f-95e9-e4a95da00358', '2026-08-13 01:58:55.892909+00', '2026-08-13 01:58:55.892909+00', 'oauth', '46262569-ecdf-460b-a6ae-636c695ff2bb'),
	('8073a497-4cde-4710-8dcc-d685716a6010', '2026-08-14 06:52:38.205566+00', '2026-08-14 06:52:38.205566+00', 'oauth', 'b592d963-7110-45e3-912e-38ac654faa05'),
	('f7a30ab6-c1ec-46d2-a238-dbac73d2f04b', '2026-08-14 07:16:52.644055+00', '2026-08-14 07:16:52.644055+00', 'oauth', '4488e59e-a329-47e3-b3ec-ef96364e0e47'),
	('c6a2fcab-dfc3-42f6-800e-b22e17628f0b', '2026-09-29 10:25:02.762507+00', '2026-09-29 10:25:02.762507+00', 'password', 'b06a7d89-27d6-485c-8bf8-96a21f855d4b'),
	('c3533dd9-9d34-439d-8200-c7732b1ebe26', '2026-10-05 07:55:35.288675+00', '2026-10-05 07:55:35.288675+00', 'oauth', '30f70d1e-36a6-4f4b-96f0-ba904b25a08c'),
	('07583a4a-3d11-4f44-bacc-91a99b967c7e', '2026-10-09 13:21:35.302233+00', '2026-10-09 13:21:35.302233+00', 'oauth', '3f91924c-3c54-422c-8eb5-5cd6b61fd1bd'),
	('e591dcff-f123-4425-a78c-58c1691884c7', '2026-10-12 06:17:10.716814+00', '2026-10-12 06:17:10.716814+00', 'oauth', '0eaa4d42-dbc8-4d63-b2dd-65ddb8549421'),
	('c66cfe08-b100-485f-9f99-4e98687e336d', '2026-10-12 07:25:13.063796+00', '2026-10-12 07:25:13.063796+00', 'oauth', 'ecaeda02-c3ee-4531-b54d-007bae6e7cf6'),
	('213bf87c-bcba-40c0-b58b-683d2f54629d', '2026-10-12 08:29:27.658097+00', '2026-10-12 08:29:27.658097+00', 'password', '877913e7-f856-46c1-9360-1640266fb1ae'),
	('513012c0-19ec-4d7f-92b6-784347cfcb2e', '2026-10-12 08:31:39.412613+00', '2026-10-12 08:31:39.412613+00', 'password', 'ae5ea7b2-afdc-4a71-9676-5781473cd579'),
	('2ec10261-1c63-4787-b5e9-1d476323a7b2', '2026-10-12 08:32:14.241952+00', '2026-10-12 08:32:14.241952+00', 'password', '111d15e9-9d7f-465d-9ed2-2a413af975f6'),
	('040483d0-4ccd-4c13-8a7a-2f861f1e46a1', '2026-10-12 08:32:29.844503+00', '2026-10-12 08:32:29.844503+00', 'password', '703d70a2-18d9-451a-ba1e-d245d8c969f9'),
	('d80854ac-fd18-4a2b-b499-cffdee598d1b', '2026-10-12 08:40:14.556238+00', '2026-10-12 08:40:14.556238+00', 'password', 'fb3851cf-4b29-44ad-a65c-17336c253c97'),
	('aea9c616-6caa-4647-b221-52e5421e0041', '2026-10-12 08:41:20.518712+00', '2026-10-12 08:41:20.518712+00', 'password', 'ec4c138b-ab7d-410a-9120-7ca5754655b0'),
	('49a0673c-6837-4e60-99a2-8d7346c0657e', '2026-10-12 08:43:10.772441+00', '2026-10-12 08:43:10.772441+00', 'password', 'd026a1b3-82db-4014-9ea1-41bf5425ff4f'),
	('41756a41-62da-449f-8f8c-71443dca7566', '2026-10-12 08:59:36.512691+00', '2026-10-12 08:59:36.512691+00', 'password', '8d86866f-407c-4920-9206-c10892f2249c'),
	('09483132-2987-419c-b827-f8323fc39989', '2026-10-12 09:13:20.079823+00', '2026-10-12 09:13:20.079823+00', 'password', '38f328c7-23ef-4107-aa29-bdf8c8855dac'),
	('84df9429-b3f2-4826-be78-c3ebad21b6fd', '2026-10-12 09:16:58.21612+00', '2026-10-12 09:16:58.21612+00', 'password', '753850c9-2d03-456f-9091-086a24f4d096'),
	('28709066-26ed-4939-b68e-50478a86432a', '2026-11-16 07:52:22.119219+00', '2026-11-16 07:52:22.119219+00', 'oauth', '1ed39a31-5c75-48d2-a9f5-3cc6135c91af'),
	('ae39435a-3a37-4679-86b2-a3b09bbcfc55', '2026-11-16 07:52:48.073485+00', '2026-11-16 07:52:48.073485+00', 'oauth', '2d6277c5-226c-4a2c-b4db-e156e45a5331');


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

INSERT INTO "auth"."one_time_tokens" ("id", "user_id", "token_type", "token_hash", "relates_to", "created_at", "updated_at", "expires_at", "link_token_hash") VALUES
	('7cb26c6c-8b3c-41c8-9f0f-61f7c1e5e51d', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', 'recovery_token', 'pkce_16bf3f49d99c3ff4f4bf5506c74735e79bf0f26b5322b7fe1bef7a6a', 'test123457123@gmail.com', '2026-09-24 11:44:37.70584', '2026-09-24 11:44:37.70584', NULL, NULL);


--
-- Data for Name: refresh_tokens; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

INSERT INTO "auth"."refresh_tokens" ("instance_id", "id", "token", "user_id", "revoked", "created_at", "updated_at", "parent", "session_id") VALUES
	('00000000-0000-0000-0000-000000000000', 142, 'svcdvgkiiuim', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-05 06:05:22.255888+00', '2026-08-05 07:04:44.988283+00', NULL, 'f62c2a6f-9aae-4b63-aa3b-0a20d46b04f0'),
	('00000000-0000-0000-0000-000000000000', 214, 'qcuwo3kh3dfu', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-14 08:46:04.004835+00', '2026-08-14 09:45:31.454669+00', 'abt66s7fj6ty', 'ad252aad-945e-4982-a957-51b18e47d562'),
	('00000000-0000-0000-0000-000000000000', 145, 'q5i7o4tqehym', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-05 07:38:24.055534+00', '2026-08-05 08:37:54.317075+00', 'pbdn4ha2gudk', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 148, 'szor7l2g5dxj', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-05 09:03:37.153081+00', '2026-08-05 10:02:59.62761+00', 'yn4lahno6bzb', 'f62c2a6f-9aae-4b63-aa3b-0a20d46b04f0'),
	('00000000-0000-0000-0000-000000000000', 217, 'z4wkk7oswuob', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-14 11:44:26.479442+00', '2026-08-14 12:43:50.725316+00', 'aci26wrosqr4', 'ad252aad-945e-4982-a957-51b18e47d562'),
	('00000000-0000-0000-0000-000000000000', 151, 'zepwwo2bexqn', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-05 10:36:44.226106+00', '2026-08-05 11:36:11.716037+00', '2vb4fx6ldue5', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 264, 'j3zb4uladjh3', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', true, '2026-09-29 12:23:49.607968+00', '2026-09-29 13:23:19.962973+00', 'yprt6iolnn5n', 'c6a2fcab-dfc3-42f6-800e-b22e17628f0b'),
	('00000000-0000-0000-0000-000000000000', 154, '6cb4ap325333', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-05 12:01:54.731029+00', '2026-08-05 13:01:24.554898+00', 'r3zjovh3dyzc', 'f62c2a6f-9aae-4b63-aa3b-0a20d46b04f0'),
	('00000000-0000-0000-0000-000000000000', 220, 'xkl6ubikk2ij', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-14 13:43:15.529175+00', '2026-08-17 04:37:35.758805+00', 'g5kz7ssnd2ok', 'ad252aad-945e-4982-a957-51b18e47d562'),
	('00000000-0000-0000-0000-000000000000', 157, 'jjwggm7llmdn', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-05 13:35:09.710967+00', '2026-08-06 13:42:48.97513+00', 'civop5ufb4wx', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 200, 'hn4unomsbwex', '43258ae6-597b-4ddd-9e62-8139f40273c9', true, '2026-08-13 01:58:55.859853+00', '2026-08-23 07:27:17.756248+00', NULL, 'ba7fdbae-f495-4d0f-95e9-e4a95da00358'),
	('00000000-0000-0000-0000-000000000000', 160, 'b4ta2zv34h33', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-06 13:42:48.981344+00', '2026-08-07 06:00:32.456629+00', 'jjwggm7llmdn', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 165, 'mvptoumfttvp', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-07 07:58:35.532996+00', '2026-08-07 08:58:05.7079+00', '3cw6cguz2wqa', 'f62c2a6f-9aae-4b63-aa3b-0a20d46b04f0'),
	('00000000-0000-0000-0000-000000000000', 166, 'ovfcrf2dgqyh', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-07 07:59:29.19723+00', '2026-08-07 08:58:59.389863+00', 'a7ygij3fqaro', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 267, 'prujc3pilvgr', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', true, '2026-09-30 06:30:49.765791+00', '2026-09-30 07:30:10.160943+00', 'bglfxpwl6rs6', 'c6a2fcab-dfc3-42f6-800e-b22e17628f0b'),
	('00000000-0000-0000-0000-000000000000', 173, 'rwjpk57eccuu', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-10 10:08:49.637096+00', '2026-08-10 11:08:11.555588+00', 'ohovvyc6d6ra', 'f62c2a6f-9aae-4b63-aa3b-0a20d46b04f0'),
	('00000000-0000-0000-0000-000000000000', 270, 'wpxxpubwqopf', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', true, '2026-09-30 09:58:41.483469+00', '2026-09-30 11:14:26.086351+00', 'rg5xsn7t67rv', 'c6a2fcab-dfc3-42f6-800e-b22e17628f0b'),
	('00000000-0000-0000-0000-000000000000', 176, '6tf73njmafxt', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-10 13:07:09.083581+00', '2026-08-11 05:08:50.990337+00', '5udxldm7kc6f', 'f62c2a6f-9aae-4b63-aa3b-0a20d46b04f0'),
	('00000000-0000-0000-0000-000000000000', 170, 'diah66hezvte', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-07 13:29:22.615733+00', '2026-08-11 05:36:18.539055+00', NULL, 'b9eb7530-0827-4d5e-94c0-416704c06b3b'),
	('00000000-0000-0000-0000-000000000000', 273, 'ewhcjvv4uqy5', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', false, '2026-09-30 13:13:13.3514+00', '2026-09-30 13:13:13.3514+00', '4zvi7edipfpa', 'c6a2fcab-dfc3-42f6-800e-b22e17628f0b'),
	('00000000-0000-0000-0000-000000000000', 179, 'yrg2iehj7pnj', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-11 05:36:18.544397+00', '2026-08-11 06:37:18.412345+00', 'diah66hezvte', 'b9eb7530-0827-4d5e-94c0-416704c06b3b'),
	('00000000-0000-0000-0000-000000000000', 182, 'nzkcvwo7ov25', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-11 07:36:44.455603+00', '2026-08-11 08:40:41.870709+00', 'xb647cswvtzi', 'b9eb7530-0827-4d5e-94c0-416704c06b3b'),
	('00000000-0000-0000-0000-000000000000', 276, '2veug3xne4qw', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-05 09:54:29.410767+00', '2026-10-05 10:53:59.049136+00', 'xohrtyillpna', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 185, 'bhsaxbert5of', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-11 10:22:06.003402+00', '2026-08-11 11:21:34.561517+00', 'ug6kxzh7n6ac', '71196c6d-66cc-4119-b01c-18c6de5dde13'),
	('00000000-0000-0000-0000-000000000000', 188, 'yvghgm3dakwg', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', false, '2026-08-11 11:50:27.588602+00', '2026-08-11 11:50:27.588602+00', 'npr2wsu35wsz', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 279, 's6rfetxuzpsy', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-05 12:52:50.876311+00', '2026-10-06 09:46:37.568919+00', 'vx5km6mofcc7', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 194, 'wlwhgmv2so7a', 'a92cba64-e500-4cf9-a978-c0f3eba59ef3', true, '2026-08-12 08:03:02.967873+00', '2026-08-12 09:02:24.293685+00', 'd24tqqgmhapo', '91de3131-3b26-4223-aa12-d06d8df36c11'),
	('00000000-0000-0000-0000-000000000000', 191, '4cfqoqobpzrj', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-11 13:35:28.46828+00', '2026-08-12 12:01:05.877398+00', 'fdbv3uu423fo', 'ad252aad-945e-4982-a957-51b18e47d562'),
	('00000000-0000-0000-0000-000000000000', 197, 'fvpbt24lbwht', 'a92cba64-e500-4cf9-a978-c0f3eba59ef3', true, '2026-08-12 12:03:03.53297+00', '2026-08-12 13:02:30.270735+00', NULL, '5741a13f-b297-4258-9040-d14e1d343b87'),
	('00000000-0000-0000-0000-000000000000', 282, '6rxcjl2qqbqn', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-06 11:45:31.299347+00', '2026-10-06 12:44:59.104707+00', 'vrkve3kfsk5b', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 285, '6usap7xaktq4', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-07 05:15:40.554479+00', '2026-10-07 06:15:08.209108+00', 'sdlwqqijemkl', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 288, 'taumh3uhgbhk', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-07 08:14:00.756935+00', '2026-10-07 09:13:20.718337+00', 'z6k2tkxmym3z', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 212, 'cel7brqtcoqj', 'e1b0785d-1788-4629-97de-19a5faa756f3', false, '2026-08-14 07:54:21.093881+00', '2026-08-14 07:54:21.093881+00', 'tcn7mect5ynz', '8073a497-4cde-4710-8dcc-d685716a6010'),
	('00000000-0000-0000-0000-000000000000', 290, '65ibbjgsvxoe', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-07 10:16:15.408932+00', '2026-10-07 11:15:40.83178+00', 'mjwbne6o7obj', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 292, 'inz2ve7wfkcm', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-07 12:15:04.996674+00', '2026-10-07 13:14:28.751033+00', 'c63rwbvhhsp6', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 294, 'w6jqjctrm5nn', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-08 05:07:38.101559+00', '2026-10-08 06:07:08.581739+00', '5lg35sdsjuf3', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 296, 'qk3vo2b2k5xz', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-08 07:06:38.647272+00', '2026-10-08 08:06:08.584516+00', '6e6h3yawvhoq', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 297, 'v4n5o4sagxah', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-08 08:06:08.590909+00', '2026-10-08 10:52:20.397792+00', 'qk3vo2b2k5xz', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 298, 'wta5t6zjdr5g', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-08 10:52:20.404641+00', '2026-10-08 11:51:50.102932+00', 'v4n5o4sagxah', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 299, 'm7pdpxuylw2u', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-08 11:51:50.11136+00', '2026-10-08 12:51:17.95726+00', 'wta5t6zjdr5g', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 300, '3mpbuwwpceib', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-08 12:51:17.961269+00', '2026-10-09 05:24:34.141653+00', 'm7pdpxuylw2u', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 301, 'e3oydor3duh6', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-09 05:24:34.165292+00', '2026-10-09 06:23:56.363883+00', '3mpbuwwpceib', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 302, 'huuzk6vfkp7y', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-09 06:23:56.376517+00', '2026-10-09 09:58:50.282481+00', 'e3oydor3duh6', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 303, 's56j7tu73hdo', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-09 09:58:50.296034+00', '2026-10-09 10:58:11.40674+00', 'huuzk6vfkp7y', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 304, 'x7k44wtd4efg', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-09 10:58:11.411004+00', '2026-10-09 11:57:41.215326+00', 's56j7tu73hdo', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 305, 'rwhuotyn6qff', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-09 11:57:41.223097+00', '2026-10-09 12:57:06.357061+00', 'x7k44wtd4efg', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 307, 'y2eh3oleh6wo', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', false, '2026-10-09 13:21:35.274949+00', '2026-10-09 13:21:35.274949+00', NULL, '07583a4a-3d11-4f44-bacc-91a99b967c7e'),
	('00000000-0000-0000-0000-000000000000', 223, '2ldxflhkzqng', '43258ae6-597b-4ddd-9e62-8139f40273c9', true, '2026-08-23 07:27:17.77532+00', '2026-10-11 13:18:58.236051+00', 'hn4unomsbwex', 'ba7fdbae-f495-4d0f-95e9-e4a95da00358'),
	('00000000-0000-0000-0000-000000000000', 308, 'fpr6lg7m3fbx', '43258ae6-597b-4ddd-9e62-8139f40273c9', false, '2026-10-11 13:18:58.251875+00', '2026-10-11 13:18:58.251875+00', '2ldxflhkzqng', 'ba7fdbae-f495-4d0f-95e9-e4a95da00358'),
	('00000000-0000-0000-0000-000000000000', 306, 'minv6c32evl5', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-09 12:57:06.362792+00', '2026-10-12 05:01:19.651864+00', 'rwhuotyn6qff', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 309, 'z66kvij454tb', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-12 05:01:19.659848+00', '2026-10-12 06:00:40.009752+00', 'minv6c32evl5', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 198, 'abt66s7fj6ty', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-12 13:00:32.8761+00', '2026-08-14 08:46:04.000652+00', 'j7kvluolpqha', 'ad252aad-945e-4982-a957-51b18e47d562'),
	('00000000-0000-0000-0000-000000000000', 143, 'pbdn4ha2gudk', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-05 06:39:00.813832+00', '2026-08-05 07:38:24.050752+00', 'ewjajdbfgs2l', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 146, 'yn4lahno6bzb', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-05 08:04:12.4814+00', '2026-08-05 09:03:37.145981+00', '24zldm7yiqgj', 'f62c2a6f-9aae-4b63-aa3b-0a20d46b04f0'),
	('00000000-0000-0000-0000-000000000000', 215, 'xhgv7nybmn7k', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-14 09:45:31.461552+00', '2026-08-14 10:45:01.744428+00', 'qcuwo3kh3dfu', 'ad252aad-945e-4982-a957-51b18e47d562'),
	('00000000-0000-0000-0000-000000000000', 149, '2vb4fx6ldue5', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-05 09:37:23.829883+00', '2026-08-05 10:36:44.220996+00', 'r7xwwyoht45a', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 262, 'eyvsivjvyck6', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', true, '2026-09-29 10:25:02.759262+00', '2026-09-29 11:24:25.13031+00', NULL, 'c6a2fcab-dfc3-42f6-800e-b22e17628f0b'),
	('00000000-0000-0000-0000-000000000000', 152, 'r3zjovh3dyzc', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-05 11:02:29.408543+00', '2026-08-05 12:01:54.726903+00', 'tvsaonfzsb43', 'f62c2a6f-9aae-4b63-aa3b-0a20d46b04f0'),
	('00000000-0000-0000-0000-000000000000', 192, 'ekatpjtvsali', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-11 13:41:18.467298+00', '2026-08-14 13:04:33.13935+00', 'p7bepb27tgip', 'c978ccac-d140-451a-acde-a492b5230bf8'),
	('00000000-0000-0000-0000-000000000000', 155, 'civop5ufb4wx', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-05 12:35:39.921047+00', '2026-08-05 13:35:09.699341+00', 'oadredxvyffj', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 218, 'g5kz7ssnd2ok', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-14 12:43:50.730284+00', '2026-08-14 13:43:15.525352+00', 'z4wkk7oswuob', 'ad252aad-945e-4982-a957-51b18e47d562'),
	('00000000-0000-0000-0000-000000000000', 158, 'mdrcymwbdhpd', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-06 12:10:31.630552+00', '2026-08-06 13:33:35.220009+00', 'uvjwywxtfdac', 'f62c2a6f-9aae-4b63-aa3b-0a20d46b04f0'),
	('00000000-0000-0000-0000-000000000000', 213, 'wuxqp3age5mx', '43258ae6-597b-4ddd-9e62-8139f40273c9', true, '2026-08-14 08:16:17.167075+00', '2026-08-17 04:34:24.053061+00', 'lplqweozwgii', 'f7a30ab6-c1ec-46d2-a238-dbac73d2f04b'),
	('00000000-0000-0000-0000-000000000000', 221, 'nv6v7baihd5u', '43258ae6-597b-4ddd-9e62-8139f40273c9', false, '2026-08-17 04:34:24.072421+00', '2026-08-17 04:34:24.072421+00', 'wuxqp3age5mx', 'f7a30ab6-c1ec-46d2-a238-dbac73d2f04b'),
	('00000000-0000-0000-0000-000000000000', 161, '56pg5jmjcaiv', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-07 05:59:36.400609+00', '2026-08-07 06:59:05.533352+00', '2kkuslji6psj', 'f62c2a6f-9aae-4b63-aa3b-0a20d46b04f0'),
	('00000000-0000-0000-0000-000000000000', 162, 'gsvra5ihunze', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-07 06:00:32.457367+00', '2026-08-07 06:59:59.142086+00', 'b4ta2zv34h33', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 265, 'eev5i4quxwzf', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', true, '2026-09-29 13:23:19.971701+00', '2026-09-30 05:31:21.65106+00', 'j3zb4uladjh3', 'c6a2fcab-dfc3-42f6-800e-b22e17628f0b'),
	('00000000-0000-0000-0000-000000000000', 167, 'b2xz6r7ot2rc', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-07 08:58:05.712369+00', '2026-08-07 09:57:28.848734+00', 'mvptoumfttvp', 'f62c2a6f-9aae-4b63-aa3b-0a20d46b04f0'),
	('00000000-0000-0000-0000-000000000000', 171, 'xy7kk6tuvps7', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-10 08:09:51.523802+00', '2026-08-10 09:09:20.333498+00', 'tfuev65gtn62', 'f62c2a6f-9aae-4b63-aa3b-0a20d46b04f0'),
	('00000000-0000-0000-0000-000000000000', 268, 'jxktxu7zc4tb', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', true, '2026-09-30 07:30:10.174782+00', '2026-09-30 08:59:13.262087+00', 'prujc3pilvgr', 'c6a2fcab-dfc3-42f6-800e-b22e17628f0b'),
	('00000000-0000-0000-0000-000000000000', 174, 'kbn6opv7ixpe', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-10 11:08:11.565257+00', '2026-08-10 12:07:40.635826+00', 'rwjpk57eccuu', 'f62c2a6f-9aae-4b63-aa3b-0a20d46b04f0'),
	('00000000-0000-0000-0000-000000000000', 177, 'li4e7gv5jlh3', '43258ae6-597b-4ddd-9e62-8139f40273c9', false, '2026-08-11 04:39:10.765255+00', '2026-08-11 04:39:10.765255+00', NULL, 'ce0a01f4-bc51-4237-95ad-1dc811781ad6'),
	('00000000-0000-0000-0000-000000000000', 180, 'xkcxrzpd3djw', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', false, '2026-08-11 06:08:19.351701+00', '2026-08-11 06:08:19.351701+00', 'wiqajusbzkpd', 'f62c2a6f-9aae-4b63-aa3b-0a20d46b04f0'),
	('00000000-0000-0000-0000-000000000000', 183, 'qjcr7poeixhs', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', false, '2026-08-11 08:40:41.877912+00', '2026-08-11 08:40:41.877912+00', 'nzkcvwo7ov25', 'b9eb7530-0827-4d5e-94c0-416704c06b3b'),
	('00000000-0000-0000-0000-000000000000', 168, 'scqkbmgdlhbp', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-07 08:58:59.392529+00', '2026-08-11 10:51:02.850043+00', 'ovfcrf2dgqyh', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 186, 'npr2wsu35wsz', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-11 10:51:02.856908+00', '2026-08-11 11:50:27.582091+00', 'scqkbmgdlhbp', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 271, 'svjr54la4vdx', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', true, '2026-09-30 11:14:26.091683+00', '2026-09-30 12:13:50.924657+00', 'wpxxpubwqopf', 'c6a2fcab-dfc3-42f6-800e-b22e17628f0b'),
	('00000000-0000-0000-0000-000000000000', 189, 'fdbv3uu423fo', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-11 12:36:01.897762+00', '2026-08-11 13:35:28.456172+00', NULL, 'ad252aad-945e-4982-a957-51b18e47d562'),
	('00000000-0000-0000-0000-000000000000', 195, 'vnicmtywrcct', 'a92cba64-e500-4cf9-a978-c0f3eba59ef3', false, '2026-08-12 09:02:24.303764+00', '2026-08-12 09:02:24.303764+00', 'wlwhgmv2so7a', '91de3131-3b26-4223-aa12-d06d8df36c11'),
	('00000000-0000-0000-0000-000000000000', 274, 'lhlai7wiczpi', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-05 07:55:35.273993+00', '2026-10-05 08:54:59.996874+00', NULL, 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 277, 'gtudg3yc7jfy', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-05 10:53:59.05749+00', '2026-10-05 11:53:21.012803+00', '2veug3xne4qw', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 280, 'bdfvr4taluz6', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-06 09:46:37.58726+00', '2026-10-06 10:46:03.759889+00', 's6rfetxuzpsy', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 283, '6ymwaxmsx22k', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-06 12:44:59.109873+00', '2026-10-06 13:44:21.858607+00', '6rxcjl2qqbqn', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 210, 'tcn7mect5ynz', 'e1b0785d-1788-4629-97de-19a5faa756f3', true, '2026-08-14 06:52:38.182798+00', '2026-08-14 07:54:21.082804+00', NULL, '8073a497-4cde-4710-8dcc-d685716a6010'),
	('00000000-0000-0000-0000-000000000000', 286, 'dnxwlc5shtji', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-07 06:15:08.214743+00', '2026-10-07 07:14:38.087369+00', '6usap7xaktq4', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 289, 'mjwbne6o7obj', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-07 09:13:20.731876+00', '2026-10-07 10:16:15.404717+00', 'taumh3uhgbhk', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 291, 'c63rwbvhhsp6', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-07 11:15:40.848142+00', '2026-10-07 12:15:04.98875+00', '65ibbjgsvxoe', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 293, '5lg35sdsjuf3', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-07 13:14:28.758705+00', '2026-10-08 05:07:38.087866+00', 'inz2ve7wfkcm', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 295, '6e6h3yawvhoq', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-08 06:07:08.587297+00', '2026-10-08 07:06:38.641671+00', 'w6jqjctrm5nn', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 83, 'bhw4gu3sq6k2', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-07-30 10:48:08.024992+00', '2026-07-30 11:47:32.534286+00', NULL, 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 85, 'wnnyxb4i6f4e', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-07-30 11:47:32.54112+00', '2026-07-30 12:47:00.897675+00', 'bhw4gu3sq6k2', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 87, 'sbtbwcevei5g', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-07-30 12:47:00.904511+00', '2026-07-31 05:57:26.916403+00', 'wnnyxb4i6f4e', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 88, '5vnarnk2p6uq', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-07-31 05:57:26.939866+00', '2026-07-31 06:56:49.999796+00', 'sbtbwcevei5g', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 90, 'yga6l7jgquop', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-07-31 06:56:50.009726+00', '2026-07-31 07:56:13.747275+00', '5vnarnk2p6uq', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 92, 'qc3myi5mnkwj', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-07-31 07:56:13.758568+00', '2026-07-31 08:55:43.901595+00', 'yga6l7jgquop', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 94, 'mysr7wlkl4y6', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-07-31 08:55:43.913035+00', '2026-07-31 09:55:13.712615+00', 'qc3myi5mnkwj', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 96, 'qvolzozau44t', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-07-31 09:55:13.722521+00', '2026-07-31 10:54:41.268749+00', 'mysr7wlkl4y6', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 98, '7ackq3o6r4zr', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-07-31 10:54:41.287178+00', '2026-07-31 11:54:11.19188+00', 'qvolzozau44t', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 100, 'd5alng23chqu', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-07-31 11:54:11.199763+00', '2026-07-31 12:53:41.034282+00', '7ackq3o6r4zr', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 102, '6oqzz5xptfcq', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-07-31 12:53:41.044107+00', '2026-07-31 13:53:02.850746+00', 'd5alng23chqu', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 104, 'q6mcmgj2uvoq', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-07-31 13:53:02.863903+00', '2026-08-03 05:06:37.971981+00', '6oqzz5xptfcq', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 133, 'iafc7re6gp4x', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-04 11:47:34.169801+00', '2026-08-04 12:46:59.958159+00', '7pmahdcttnvc', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 140, 'ewjajdbfgs2l', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-05 05:39:39.212219+00', '2026-08-05 06:39:00.801664+00', 'ab3sjygclwzj', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 144, '24zldm7yiqgj', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-05 07:04:44.999771+00', '2026-08-05 08:04:12.471353+00', 'svcdvgkiiuim', 'f62c2a6f-9aae-4b63-aa3b-0a20d46b04f0'),
	('00000000-0000-0000-0000-000000000000', 216, 'aci26wrosqr4', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-14 10:45:01.754352+00', '2026-08-14 11:44:26.470283+00', 'xhgv7nybmn7k', 'ad252aad-945e-4982-a957-51b18e47d562'),
	('00000000-0000-0000-0000-000000000000', 135, 'm2zmqg7ke6hb', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-04 12:46:59.965628+00', '2026-08-04 13:46:25.919775+00', 'iafc7re6gp4x', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 107, 'mnskz2xi4s63', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-03 05:06:37.977638+00', '2026-08-03 06:31:15.823151+00', 'q6mcmgj2uvoq', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 147, 'r7xwwyoht45a', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-05 08:37:54.321182+00', '2026-08-05 09:37:23.823296+00', 'q5i7o4tqehym', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 219, 'tbdw3y6tpo6q', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', false, '2026-08-14 13:04:33.14426+00', '2026-08-14 13:04:33.14426+00', 'ekatpjtvsali', 'c978ccac-d140-451a-acde-a492b5230bf8'),
	('00000000-0000-0000-0000-000000000000', 137, 'vvuoui4s4als', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-04 13:46:25.934323+00', '2026-08-05 04:40:11.631422+00', 'm2zmqg7ke6hb', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 109, '2mvdy7xlaidy', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-03 06:31:15.832522+00', '2026-08-03 07:30:38.210757+00', 'mnskz2xi4s63', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 150, 'tvsaonfzsb43', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-05 10:02:59.631946+00', '2026-08-05 11:02:29.402539+00', 'szor7l2g5dxj', 'f62c2a6f-9aae-4b63-aa3b-0a20d46b04f0'),
	('00000000-0000-0000-0000-000000000000', 263, 'yprt6iolnn5n', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', true, '2026-09-29 11:24:25.138974+00', '2026-09-29 12:23:49.60262+00', 'eyvsivjvyck6', 'c6a2fcab-dfc3-42f6-800e-b22e17628f0b'),
	('00000000-0000-0000-0000-000000000000', 153, 'oadredxvyffj', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-05 11:36:11.721713+00', '2026-08-05 12:35:39.914088+00', 'zepwwo2bexqn', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 111, 'qp325yzmiguy', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-03 07:30:38.21698+00', '2026-08-03 08:30:03.065641+00', '2mvdy7xlaidy', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 156, 'uvjwywxtfdac', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-05 13:01:24.564656+00', '2026-08-06 12:10:31.616815+00', '6cb4ap325333', 'f62c2a6f-9aae-4b63-aa3b-0a20d46b04f0'),
	('00000000-0000-0000-0000-000000000000', 138, 'ab3sjygclwzj', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-05 04:40:11.650524+00', '2026-08-05 05:39:39.201864+00', 'vvuoui4s4als', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 113, 'snp6d24gr3b3', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-03 08:30:03.076336+00', '2026-08-03 09:29:28.409343+00', 'qp325yzmiguy', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 266, 'bglfxpwl6rs6', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', true, '2026-09-30 05:31:21.66533+00', '2026-09-30 06:30:49.759697+00', 'eev5i4quxwzf', 'c6a2fcab-dfc3-42f6-800e-b22e17628f0b'),
	('00000000-0000-0000-0000-000000000000', 159, '2kkuslji6psj', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-06 13:33:35.22688+00', '2026-08-07 05:59:36.382911+00', 'mdrcymwbdhpd', 'f62c2a6f-9aae-4b63-aa3b-0a20d46b04f0'),
	('00000000-0000-0000-0000-000000000000', 115, '3q72efd2h5mb', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-03 09:29:28.421843+00', '2026-08-03 10:28:54.057925+00', 'snp6d24gr3b3', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 269, 'rg5xsn7t67rv', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', true, '2026-09-30 08:59:13.266351+00', '2026-09-30 09:58:41.478408+00', 'jxktxu7zc4tb', 'c6a2fcab-dfc3-42f6-800e-b22e17628f0b'),
	('00000000-0000-0000-0000-000000000000', 163, '3cw6cguz2wqa', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-07 06:59:05.537502+00', '2026-08-07 07:58:35.527361+00', '56pg5jmjcaiv', 'f62c2a6f-9aae-4b63-aa3b-0a20d46b04f0'),
	('00000000-0000-0000-0000-000000000000', 117, 'ouy7j6bcssp5', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-03 10:28:54.064741+00', '2026-08-03 11:28:19.051674+00', '3q72efd2h5mb', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 164, 'a7ygij3fqaro', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-07 06:59:59.143054+00', '2026-08-07 07:59:29.196062+00', 'gsvra5ihunze', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 272, '4zvi7edipfpa', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', true, '2026-09-30 12:13:50.929641+00', '2026-09-30 13:13:13.34213+00', 'svjr54la4vdx', 'c6a2fcab-dfc3-42f6-800e-b22e17628f0b'),
	('00000000-0000-0000-0000-000000000000', 169, 'tfuev65gtn62', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-07 09:57:28.853498+00', '2026-08-10 08:09:51.512249+00', 'b2xz6r7ot2rc', 'f62c2a6f-9aae-4b63-aa3b-0a20d46b04f0'),
	('00000000-0000-0000-0000-000000000000', 119, '4ucqtqnx72rs', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-03 11:28:19.058242+00', '2026-08-03 12:27:46.062016+00', 'ouy7j6bcssp5', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 172, 'ohovvyc6d6ra', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-10 09:09:20.341203+00', '2026-08-10 10:08:49.629712+00', 'xy7kk6tuvps7', 'f62c2a6f-9aae-4b63-aa3b-0a20d46b04f0'),
	('00000000-0000-0000-0000-000000000000', 275, 'xohrtyillpna', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-05 08:55:00.008453+00', '2026-10-05 09:54:29.404054+00', 'lhlai7wiczpi', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 121, '7ca6fabimg4h', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-03 12:27:46.075504+00', '2026-08-03 13:27:16.474384+00', '4ucqtqnx72rs', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 175, '5udxldm7kc6f', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-10 12:07:40.645746+00', '2026-08-10 13:07:09.078968+00', 'kbn6opv7ixpe', 'f62c2a6f-9aae-4b63-aa3b-0a20d46b04f0'),
	('00000000-0000-0000-0000-000000000000', 222, 'fy2jswbeqmn7', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-17 04:37:35.765148+00', '2026-09-25 10:37:13.930368+00', 'xkl6ubikk2ij', 'ad252aad-945e-4982-a957-51b18e47d562'),
	('00000000-0000-0000-0000-000000000000', 178, 'wiqajusbzkpd', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-11 05:08:50.995139+00', '2026-08-11 06:08:19.344679+00', '6tf73njmafxt', 'f62c2a6f-9aae-4b63-aa3b-0a20d46b04f0'),
	('00000000-0000-0000-0000-000000000000', 123, '4iuytpxjmjm6', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-03 13:27:16.489704+00', '2026-08-03 14:26:43.864537+00', '7ca6fabimg4h', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 241, 'g3z6ib4eaa2z', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', false, '2026-09-25 10:37:13.937507+00', '2026-09-25 10:37:13.937507+00', 'fy2jswbeqmn7', 'ad252aad-945e-4982-a957-51b18e47d562'),
	('00000000-0000-0000-0000-000000000000', 125, 'jzubn6wagedn', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-03 14:26:43.871837+00', '2026-08-04 04:47:44.942688+00', '4iuytpxjmjm6', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 181, 'xb647cswvtzi', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-11 06:37:18.417472+00', '2026-08-11 07:36:44.449957+00', 'yrg2iehj7pnj', 'b9eb7530-0827-4d5e-94c0-416704c06b3b'),
	('00000000-0000-0000-0000-000000000000', 126, 'k3mrlsiovqyv', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-04 04:47:44.96265+00', '2026-08-04 05:47:12.042831+00', 'jzubn6wagedn', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 184, 'ug6kxzh7n6ac', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-11 09:22:36.173137+00', '2026-08-11 10:22:05.997665+00', NULL, '71196c6d-66cc-4119-b01c-18c6de5dde13'),
	('00000000-0000-0000-0000-000000000000', 187, 'ti5wgtdablr2', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', false, '2026-08-11 11:21:34.577928+00', '2026-08-11 11:21:34.577928+00', 'bhsaxbert5of', '71196c6d-66cc-4119-b01c-18c6de5dde13'),
	('00000000-0000-0000-0000-000000000000', 127, 'vk7jlztg3fw4', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-04 05:47:12.049702+00', '2026-08-04 06:46:42.734877+00', 'k3mrlsiovqyv', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 278, 'vx5km6mofcc7', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-05 11:53:21.023978+00', '2026-10-05 12:52:50.870565+00', 'gtudg3yc7jfy', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 190, 'p7bepb27tgip', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-11 12:41:48.651276+00', '2026-08-11 13:41:18.461424+00', NULL, 'c978ccac-d140-451a-acde-a492b5230bf8'),
	('00000000-0000-0000-0000-000000000000', 193, 'd24tqqgmhapo', 'a92cba64-e500-4cf9-a978-c0f3eba59ef3', true, '2026-08-12 07:03:42.817771+00', '2026-08-12 08:03:02.960187+00', NULL, '91de3131-3b26-4223-aa12-d06d8df36c11'),
	('00000000-0000-0000-0000-000000000000', 281, 'vrkve3kfsk5b', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-06 10:46:03.763944+00', '2026-10-06 11:45:31.290221+00', 'bdfvr4taluz6', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 196, 'j7kvluolpqha', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', true, '2026-08-12 12:01:05.896939+00', '2026-08-12 13:00:32.864388+00', '4cfqoqobpzrj', 'ad252aad-945e-4982-a957-51b18e47d562'),
	('00000000-0000-0000-0000-000000000000', 199, 'ibsb4tbhrfkn', 'a92cba64-e500-4cf9-a978-c0f3eba59ef3', false, '2026-08-12 13:02:30.277608+00', '2026-08-12 13:02:30.277608+00', 'fvpbt24lbwht', '5741a13f-b297-4258-9040-d14e1d343b87'),
	('00000000-0000-0000-0000-000000000000', 129, '7pmahdcttnvc', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', true, '2026-08-04 06:46:42.747512+00', '2026-08-04 11:47:34.165509+00', 'vk7jlztg3fw4', 'f7b23e21-e698-4f7b-9307-395361fb4a00'),
	('00000000-0000-0000-0000-000000000000', 284, 'sdlwqqijemkl', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-06 13:44:21.865711+00', '2026-10-07 05:15:40.536769+00', '6ymwaxmsx22k', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 287, 'z6k2tkxmym3z', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-07 07:14:38.093196+00', '2026-10-07 08:14:00.752581+00', 'dnxwlc5shtji', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 211, 'lplqweozwgii', '43258ae6-597b-4ddd-9e62-8139f40273c9', true, '2026-08-14 07:16:52.639101+00', '2026-08-14 08:16:17.154759+00', NULL, 'f7a30ab6-c1ec-46d2-a238-dbac73d2f04b'),
	('00000000-0000-0000-0000-000000000000', 311, 'ryh4bm5chotx', '43258ae6-597b-4ddd-9e62-8139f40273c9', false, '2026-10-12 06:17:10.709406+00', '2026-10-12 06:17:10.709406+00', NULL, 'e591dcff-f123-4425-a78c-58c1691884c7'),
	('00000000-0000-0000-0000-000000000000', 310, 'zkw2aojn4itc', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', true, '2026-10-12 06:00:40.015123+00', '2026-10-12 07:00:04.646042+00', 'z66kvij454tb', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 312, 'sncdgqpxx2ux', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', false, '2026-10-12 07:00:04.652927+00', '2026-10-12 07:00:04.652927+00', 'zkw2aojn4itc', 'c3533dd9-9d34-439d-8200-c7732b1ebe26'),
	('00000000-0000-0000-0000-000000000000', 313, 'xj6xh2vj72tw', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', false, '2026-10-12 07:25:13.050482+00', '2026-10-12 07:25:13.050482+00', NULL, 'c66cfe08-b100-485f-9f99-4e98687e336d'),
	('00000000-0000-0000-0000-000000000000', 314, 'livxilqdf5yv', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', false, '2026-10-12 08:29:27.633287+00', '2026-10-12 08:29:27.633287+00', NULL, '213bf87c-bcba-40c0-b58b-683d2f54629d'),
	('00000000-0000-0000-0000-000000000000', 315, 'lnquvb6dttv7', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', false, '2026-10-12 08:31:39.408163+00', '2026-10-12 08:31:39.408163+00', NULL, '513012c0-19ec-4d7f-92b6-784347cfcb2e'),
	('00000000-0000-0000-0000-000000000000', 316, 'jxkyftkn7x33', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', false, '2026-10-12 08:32:14.240512+00', '2026-10-12 08:32:14.240512+00', NULL, '2ec10261-1c63-4787-b5e9-1d476323a7b2'),
	('00000000-0000-0000-0000-000000000000', 317, 'ir6g7fh2ssfk', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', false, '2026-10-12 08:32:29.842862+00', '2026-10-12 08:32:29.842862+00', NULL, '040483d0-4ccd-4c13-8a7a-2f861f1e46a1'),
	('00000000-0000-0000-0000-000000000000', 318, 'rm2iutn542pw', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', false, '2026-10-12 08:40:14.551989+00', '2026-10-12 08:40:14.551989+00', NULL, 'd80854ac-fd18-4a2b-b499-cffdee598d1b'),
	('00000000-0000-0000-0000-000000000000', 319, '766aaumhnb5c', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', false, '2026-10-12 08:41:20.512641+00', '2026-10-12 08:41:20.512641+00', NULL, 'aea9c616-6caa-4647-b221-52e5421e0041'),
	('00000000-0000-0000-0000-000000000000', 320, 'nr2xguywtvyy', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', false, '2026-10-12 08:43:10.768664+00', '2026-10-12 08:43:10.768664+00', NULL, '49a0673c-6837-4e60-99a2-8d7346c0657e'),
	('00000000-0000-0000-0000-000000000000', 322, 'txe7h4n7dbw7', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', false, '2026-10-12 08:59:36.508524+00', '2026-10-12 08:59:36.508524+00', NULL, '41756a41-62da-449f-8f8c-71443dca7566'),
	('00000000-0000-0000-0000-000000000000', 323, 'umqmoix3zhtg', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', false, '2026-10-12 09:13:20.069878+00', '2026-10-12 09:13:20.069878+00', NULL, '09483132-2987-419c-b827-f8323fc39989'),
	('00000000-0000-0000-0000-000000000000', 324, '7d3bollicfwj', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', true, '2026-10-12 09:16:58.210532+00', '2026-10-12 10:16:24.593839+00', NULL, '84df9429-b3f2-4826-be78-c3ebad21b6fd'),
	('00000000-0000-0000-0000-000000000000', 325, 'gched727pjm2', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', true, '2026-10-12 10:16:24.598059+00', '2026-10-12 11:15:54.617386+00', '7d3bollicfwj', '84df9429-b3f2-4826-be78-c3ebad21b6fd'),
	('00000000-0000-0000-0000-000000000000', 326, 'mgwzfiujylmd', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', true, '2026-10-12 11:15:54.622791+00', '2026-10-12 12:15:24.675106+00', 'gched727pjm2', '84df9429-b3f2-4826-be78-c3ebad21b6fd'),
	('00000000-0000-0000-0000-000000000000', 327, 'brgf3ae3lahq', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', true, '2026-10-12 12:15:24.68151+00', '2026-10-12 13:14:54.732758+00', 'mgwzfiujylmd', '84df9429-b3f2-4826-be78-c3ebad21b6fd'),
	('00000000-0000-0000-0000-000000000000', 328, 'a3vlrd63uslk', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', false, '2026-10-12 13:14:54.746252+00', '2026-10-12 13:14:54.746252+00', 'brgf3ae3lahq', '84df9429-b3f2-4826-be78-c3ebad21b6fd'),
	('00000000-0000-0000-0000-000000000000', 329, 'yfkxuufa2mvd', '43258ae6-597b-4ddd-9e62-8139f40273c9', false, '2026-11-16 07:52:22.09634+00', '2026-11-16 07:52:22.09634+00', NULL, '28709066-26ed-4939-b68e-50478a86432a'),
	('00000000-0000-0000-0000-000000000000', 330, 'peajud4tqcnt', 'a92cba64-e500-4cf9-a978-c0f3eba59ef3', false, '2026-11-16 07:52:48.072076+00', '2026-11-16 07:52:48.072076+00', NULL, 'ae39435a-3a37-4679-86b2-a3b09bbcfc55');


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
-- Data for Name: rooms; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."rooms" ("id", "join_code", "host_user_id", "max_players", "revision", "game_status", "current_player_id", "turn_phase", "turn_deadline", "timeout_seconds", "created_at", "updated_at", "visibility", "table_name", "invite_token", "joker_rank", "joker_suit", "joker_card_id", "joker_zone", "open_card_id", "open_card_rank", "open_card_suit") VALUES
	('538a1615-d564-477c-acda-9d2d4db45e4e', '2FAF9F66', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', 4, 1, 'waiting', NULL, NULL, NULL, 30, '2026-08-03 11:09:04.303829+00', '2026-08-03 11:09:29.092613+00', 'private', 'dfgdfg', '87b1c98d-bb06-4969-b299-9e35b01f35b9', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
	('d472e1f4-0125-497f-a71e-03bdcf7c65f8', '93687632', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', 4, 5, 'playing', 110, 'must_discard', NULL, 30, '2026-08-04 13:56:42.242867+00', '2026-08-04 14:14:24.122509+00', 'private', 'fgdfgd', 'f350eb47-14de-413a-891d-c491178cb4d2', 11, 'spades', 3771, 'joker_indicator', 3753, '9', 'spades'),
	('24781a24-d6a5-4c96-9dd6-2248eeb62f7a', '47F90377', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', 4, 4, 'playing', 112, 'must_draw', NULL, 30, '2026-08-05 06:33:55.163576+00', '2026-08-05 06:34:56.051261+00', 'private', 'fgfgg', 'd57156d9-e6af-4e64-83d5-497c14297700', 9, 'hearts', 3875, 'joker_indicator', 3849, '1', 'spades'),
	('1a302635-8655-4125-b88b-ab778b903e87', '1AC8AC9A', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', 4, 4, 'playing', 125, 'must_draw', NULL, 30, '2026-08-11 10:48:44.635182+00', '2026-08-11 10:58:22.778579+00', 'private', 'all is well', 'bc7ba1a2-a6c7-47b3-afd8-c0ef8bf7ed94', 11, 'clubs', 4395, 'joker_indicator', 4387, '12', 'clubs'),
	('7c46cd66-87d1-4ff2-8298-5dbd11b1197d', '11F800D3', 'a92cba64-e500-4cf9-a978-c0f3eba59ef3', 4, 0, 'waiting', NULL, NULL, NULL, 30, '2026-08-12 08:01:34.096894+00', '2026-08-12 08:01:34.096894+00', 'private', 'dssdf', '65f5f1d6-02c9-4e03-8dca-b3964c535df3', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
	('506f0e0f-5575-4332-b37f-807fc71397d9', 'C726DC4A', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', 4, 56, 'finished', NULL, NULL, NULL, 30, '2026-08-12 12:02:08.096599+00', '2026-08-12 13:10:20.226048+00', 'private', 'test', '7d14061f-70bc-40be-bdb2-b786f73feee9', 11, 'hearts', 4499, 'joker_indicator', 4513, '6', 'hearts'),
	('60ea0483-62d6-43fb-a51e-4e11c03406fd', '3ADF3CBD', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', 4, 9, 'playing', 102, 'must_discard', NULL, 30, '2026-08-04 11:59:29.966092+00', '2026-08-04 12:07:16.900405+00', 'private', 'dfg', '63b28cd7-44af-4ba1-a295-e17ec9e390b8', 1, 'clubs', 3355, 'joker_indicator', 3351, '11', 'clubs'),
	('676d8216-33cb-46fe-9685-d7aaa7dab6c5', '58C02801', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', 4, 2, 'waiting', NULL, NULL, NULL, 30, '2026-08-06 13:51:38.042298+00', '2026-08-14 07:20:41.300635+00', 'public', 'Luxury', 'c8058288-395f-4b54-b63b-2b8f36d5a3b8', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
	('ebc89595-240d-431b-925f-7d2dd4101306', '1D19DAD5', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', 4, 3, 'playing', 89, 'must_discard', NULL, 30, '2026-08-03 13:38:57.016495+00', '2026-08-03 13:43:33.360785+00', 'private', 'dfff', 'a485b133-9a03-4314-b0c2-fd5ff5d93f51', 12, 'spades', 2731, 'joker_indicator', 2732, '6', 'hearts'),
	('079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 'C7A09DEF', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', 4, 2, 'playing', 115, 'must_draw', NULL, 30, '2026-08-05 12:41:33.218133+00', '2026-08-05 12:44:01.243215+00', 'private', 'dfgdgdf', '8cf4eef3-98a8-40e9-9cf9-e1de542bdd4b', 1, 'clubs', 4083, 'joker_indicator', 4084, '7', 'clubs'),
	('2682653d-a341-4949-a76e-3c135d82b1d2', '81486C45', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', 4, 2, 'playing', 107, 'must_draw', NULL, 30, '2026-08-04 13:36:23.682972+00', '2026-08-04 13:36:38.090132+00', 'private', 'fghfgh', '460ebbf1-ddc5-4467-bf86-d43682b24006', 3, 'spades', 3667, 'joker_indicator', 3668, '4', 'spades'),
	('5fdc877d-12f9-46e4-a09a-e20907e8b14f', 'C6666710', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', 4, 2, 'playing', 117, 'must_draw', NULL, 30, '2026-08-05 13:26:50.201798+00', '2026-08-05 13:27:23.385697+00', 'private', 'dfgdfg', '97ec19fe-f5aa-4241-b79d-92110c3ef2ab', 9, 'clubs', 4187, 'joker_indicator', 4188, '12', 'diamonds');


--
-- Data for Name: backend_audit_log; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: players; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."players" ("id", "room_id", "user_id", "display_name", "seat_index", "is_ready", "is_connected", "card_count", "joined_at", "rematch_requested", "disconnected_at", "last_seen_at", "email", "is_joker_unlocked", "score", "final_rank") VALUES
	(85, '538a1615-d564-477c-acda-9d2d4db45e4e', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', 'dfgdgdfgdfgfg', 0, true, true, 0, '2026-08-03 11:09:04.303829+00', false, NULL, '2026-08-03 11:09:04.303829+00', 'test123457123@gmail.com', false, 0, NULL),
	(86, '538a1615-d564-477c-acda-9d2d4db45e4e', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', 'dfgdf', 1, true, true, 0, '2026-08-03 11:09:29.092613+00', false, NULL, '2026-08-03 11:09:29.092613+00', NULL, false, 0, NULL),
	(101, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', 'dfgdfgdfgdf', 0, true, true, 13, '2026-08-04 11:59:29.966092+00', false, NULL, '2026-08-04 11:59:29.966092+00', 'test123457123@gmail.com', false, 0, NULL),
	(102, '60ea0483-62d6-43fb-a51e-4e11c03406fd', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', 'dfgdfg', 1, true, true, 14, '2026-08-04 11:59:50.743809+00', false, NULL, '2026-08-04 11:59:50.743809+00', NULL, false, 0, NULL),
	(115, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', 'fdffgdfg', 0, true, true, 13, '2026-08-05 12:41:33.218133+00', false, NULL, '2026-08-05 12:41:33.218133+00', 'test123457123@gmail.com', false, 0, NULL),
	(109, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', 'fgfdgfdgdfg', 0, true, true, 13, '2026-08-04 13:56:42.242867+00', false, NULL, '2026-08-04 13:56:42.242867+00', 'test123457123@gmail.com', false, 0, NULL),
	(110, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', 'dfgfdgdfg', 1, true, true, 14, '2026-08-04 13:56:55.263843+00', false, NULL, '2026-08-04 13:56:55.263843+00', NULL, false, 0, NULL),
	(116, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', 'dfgfdgdf', 1, true, true, 13, '2026-08-05 12:42:20.923813+00', false, NULL, '2026-08-05 12:42:20.923813+00', NULL, false, 0, NULL),
	(112, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', 'sffdggfdg', 1, true, true, 13, '2026-08-05 06:34:29.260938+00', false, NULL, '2026-08-05 06:34:29.260938+00', NULL, false, 0, NULL),
	(90, 'ebc89595-240d-431b-925f-7d2dd4101306', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', 'dfgfg', 1, true, true, 13, '2026-08-03 13:39:12.615854+00', false, NULL, '2026-08-03 13:39:12.615854+00', NULL, false, 0, NULL),
	(89, 'ebc89595-240d-431b-925f-7d2dd4101306', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', 'dfgdfg dfg', 0, true, true, 14, '2026-08-03 13:38:57.016495+00', false, NULL, '2026-08-03 13:38:57.016495+00', 'test123457123@gmail.com', false, 0, NULL),
	(111, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', 'fdgfdgf', 0, true, true, 13, '2026-08-05 06:33:55.163576+00', false, NULL, '2026-08-05 06:33:55.163576+00', 'test123457123@gmail.com', false, 0, NULL),
	(117, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', 'fdgfdg', 0, true, true, 13, '2026-08-05 13:26:50.201798+00', false, NULL, '2026-08-05 13:26:50.201798+00', 'housieconnect@gmail.com', false, 0, NULL),
	(118, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', 'df4565645', 1, true, true, 13, '2026-08-05 13:27:01.492914+00', false, NULL, '2026-08-05 13:27:01.492914+00', NULL, false, 0, NULL),
	(129, '676d8216-33cb-46fe-9685-d7aaa7dab6c5', '43258ae6-597b-4ddd-9e62-8139f40273c9', 'ajay', 1, false, true, 0, '2026-08-13 02:04:28.83048+00', false, NULL, '2026-08-13 02:04:28.83048+00', NULL, false, 0, NULL),
	(123, '676d8216-33cb-46fe-9685-d7aaa7dab6c5', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', 'housie housie', 0, true, true, 0, '2026-08-06 13:51:38.042298+00', false, NULL, '2026-08-06 13:51:38.042298+00', 'housieconnect@gmail.com', false, 0, NULL),
	(107, '2682653d-a341-4949-a76e-3c135d82b1d2', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', 'dgghghfghfdghfg', 0, true, true, 13, '2026-08-04 13:36:23.682972+00', false, NULL, '2026-08-04 13:36:23.682972+00', 'housieconnect@gmail.com', false, 0, NULL),
	(108, '2682653d-a341-4949-a76e-3c135d82b1d2', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', 'fghfghfgh', 1, true, true, 13, '2026-08-04 13:36:34.970766+00', false, NULL, '2026-08-04 13:36:34.970766+00', NULL, false, 0, NULL),
	(125, '1a302635-8655-4125-b88b-ab778b903e87', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', 'vedhantha', 1, true, true, 13, '2026-08-11 10:55:52.774269+00', false, NULL, '2026-08-11 10:55:52.774269+00', NULL, false, 0, NULL),
	(124, '1a302635-8655-4125-b88b-ab778b903e87', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', 'chat', 0, true, true, 13, '2026-08-11 10:48:44.635182+00', false, NULL, '2026-08-11 10:48:44.635182+00', 'test123457123@gmail.com', false, 0, NULL),
	(126, '7c46cd66-87d1-4ff2-8298-5dbd11b1197d', 'a92cba64-e500-4cf9-a978-c0f3eba59ef3', 'dsffsdffsd', 0, true, true, 0, '2026-08-12 08:01:34.096894+00', false, NULL, '2026-08-12 08:01:34.096894+00', 'test4wielabs@gmail.com', false, 0, NULL),
	(127, '506f0e0f-5575-4332-b37f-807fc71397d9', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', 'tester', 0, true, true, 13, '2026-08-12 12:02:08.096599+00', false, NULL, '2026-08-12 12:02:08.096599+00', 'test123457123@gmail.com', true, 50, 2),
	(128, '506f0e0f-5575-4332-b37f-807fc71397d9', 'a92cba64-e500-4cf9-a978-c0f3eba59ef3', 'hello', 1, true, true, 14, '2026-08-12 12:03:23.291654+00', false, NULL, '2026-08-12 12:03:23.291654+00', NULL, true, 115, 1);


--
-- Data for Name: game_cards; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."game_cards" ("id", "room_id", "deck_index", "suit", "rank", "zone", "owner_player_id", "pile_position", "created_at", "is_printed_joker") VALUES
	(4478, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'diamonds', 13, 'player_hand', 128, 13, '2026-08-12 12:06:14.623015+00', false),
	(3360, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'diamonds', 8, 'draw_pile', NULL, 32, '2026-08-04 11:59:56.464826+00', false),
	(3361, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'hearts', 11, 'draw_pile', NULL, 33, '2026-08-04 11:59:56.464826+00', false),
	(3362, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'diamonds', 12, 'draw_pile', NULL, 34, '2026-08-04 11:59:56.464826+00', false),
	(3363, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'hearts', 1, 'draw_pile', NULL, 35, '2026-08-04 11:59:56.464826+00', false),
	(3364, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'spades', 13, 'draw_pile', NULL, 36, '2026-08-04 11:59:56.464826+00', false),
	(3365, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'spades', 3, 'draw_pile', NULL, 37, '2026-08-04 11:59:56.464826+00', false),
	(3366, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'diamonds', 5, 'draw_pile', NULL, 38, '2026-08-04 11:59:56.464826+00', false),
	(3367, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'hearts', 9, 'draw_pile', NULL, 39, '2026-08-04 11:59:56.464826+00', false),
	(3368, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'diamonds', 4, 'draw_pile', NULL, 40, '2026-08-04 11:59:56.464826+00', false),
	(3369, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'diamonds', 1, 'draw_pile', NULL, 41, '2026-08-04 11:59:56.464826+00', false),
	(3370, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'clubs', 12, 'draw_pile', NULL, 42, '2026-08-04 11:59:56.464826+00', false),
	(3371, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'diamonds', 11, 'draw_pile', NULL, 43, '2026-08-04 11:59:56.464826+00', false),
	(3372, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'diamonds', 9, 'draw_pile', NULL, 44, '2026-08-04 11:59:56.464826+00', false),
	(3373, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'diamonds', 9, 'draw_pile', NULL, 45, '2026-08-04 11:59:56.464826+00', false),
	(3374, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'diamonds', 6, 'draw_pile', NULL, 46, '2026-08-04 11:59:56.464826+00', false),
	(3375, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'clubs', 9, 'draw_pile', NULL, 47, '2026-08-04 11:59:56.464826+00', false),
	(3376, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'clubs', 4, 'draw_pile', NULL, 48, '2026-08-04 11:59:56.464826+00', false),
	(3377, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'clubs', 7, 'draw_pile', NULL, 49, '2026-08-04 11:59:56.464826+00', false),
	(3378, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'hearts', 5, 'draw_pile', NULL, 50, '2026-08-04 11:59:56.464826+00', false),
	(3379, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'spades', 10, 'draw_pile', NULL, 51, '2026-08-04 11:59:56.464826+00', false),
	(3380, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'clubs', 12, 'draw_pile', NULL, 52, '2026-08-04 11:59:56.464826+00', false),
	(3381, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'clubs', 10, 'draw_pile', NULL, 53, '2026-08-04 11:59:56.464826+00', false),
	(3382, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'diamonds', 4, 'draw_pile', NULL, 54, '2026-08-04 11:59:56.464826+00', false),
	(3383, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'clubs', 3, 'draw_pile', NULL, 55, '2026-08-04 11:59:56.464826+00', false),
	(3384, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'clubs', 11, 'draw_pile', NULL, 56, '2026-08-04 11:59:56.464826+00', false),
	(3385, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'hearts', 5, 'draw_pile', NULL, 57, '2026-08-04 11:59:56.464826+00', false),
	(3386, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'clubs', 2, 'draw_pile', NULL, 58, '2026-08-04 11:59:56.464826+00', false),
	(3387, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'clubs', 6, 'draw_pile', NULL, 59, '2026-08-04 11:59:56.464826+00', false),
	(3388, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'diamonds', 10, 'draw_pile', NULL, 60, '2026-08-04 11:59:56.464826+00', false),
	(3357, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'spades', 7, 'player_hand', 102, NULL, '2026-08-04 11:59:56.464826+00', false),
	(3358, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'spades', 4, 'player_hand', 101, NULL, '2026-08-04 11:59:56.464826+00', false),
	(3359, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'spades', 6, 'player_hand', 102, NULL, '2026-08-04 11:59:56.464826+00', false),
	(3389, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'diamonds', 2, 'draw_pile', NULL, 61, '2026-08-04 11:59:56.464826+00', false),
	(3390, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'hearts', 12, 'draw_pile', NULL, 62, '2026-08-04 11:59:56.464826+00', false),
	(3391, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'spades', 8, 'draw_pile', NULL, 63, '2026-08-04 11:59:56.464826+00', false),
	(3392, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'hearts', 8, 'draw_pile', NULL, 64, '2026-08-04 11:59:56.464826+00', false),
	(3393, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'clubs', 2, 'draw_pile', NULL, 65, '2026-08-04 11:59:56.464826+00', false),
	(3394, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'diamonds', 7, 'draw_pile', NULL, 66, '2026-08-04 11:59:56.464826+00', false),
	(3395, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'clubs', 6, 'draw_pile', NULL, 67, '2026-08-04 11:59:56.464826+00', false),
	(3396, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'hearts', 7, 'draw_pile', NULL, 68, '2026-08-04 11:59:56.464826+00', false),
	(3397, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'spades', 9, 'draw_pile', NULL, 69, '2026-08-04 11:59:56.464826+00', false),
	(3398, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'diamonds', 12, 'draw_pile', NULL, 70, '2026-08-04 11:59:56.464826+00', false),
	(3399, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'hearts', 4, 'draw_pile', NULL, 71, '2026-08-04 11:59:56.464826+00', false),
	(3400, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'diamonds', 13, 'draw_pile', NULL, 72, '2026-08-04 11:59:56.464826+00', false),
	(3401, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'clubs', 8, 'draw_pile', NULL, 73, '2026-08-04 11:59:56.464826+00', false),
	(3402, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'clubs', 4, 'draw_pile', NULL, 74, '2026-08-04 11:59:56.464826+00', false),
	(3403, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'diamonds', 13, 'draw_pile', NULL, 75, '2026-08-04 11:59:56.464826+00', false),
	(3404, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'spades', 3, 'draw_pile', NULL, 76, '2026-08-04 11:59:56.464826+00', false),
	(3405, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'hearts', 12, 'draw_pile', NULL, 77, '2026-08-04 11:59:56.464826+00', false),
	(3406, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'hearts', 9, 'draw_pile', NULL, 78, '2026-08-04 11:59:56.464826+00', false),
	(3407, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'spades', 1, 'draw_pile', NULL, 79, '2026-08-04 11:59:56.464826+00', false),
	(3408, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'spades', 13, 'draw_pile', NULL, 80, '2026-08-04 11:59:56.464826+00', false),
	(3409, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'hearts', 3, 'draw_pile', NULL, 81, '2026-08-04 11:59:56.464826+00', false),
	(3410, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'diamonds', 11, 'draw_pile', NULL, 82, '2026-08-04 11:59:56.464826+00', false),
	(3411, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'spades', 7, 'draw_pile', NULL, 83, '2026-08-04 11:59:56.464826+00', false),
	(3412, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'hearts', 1, 'draw_pile', NULL, 84, '2026-08-04 11:59:56.464826+00', false),
	(3413, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'hearts', 3, 'draw_pile', NULL, 85, '2026-08-04 11:59:56.464826+00', false),
	(3414, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'hearts', 7, 'draw_pile', NULL, 86, '2026-08-04 11:59:56.464826+00', false),
	(3415, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'diamonds', 1, 'draw_pile', NULL, 87, '2026-08-04 11:59:56.464826+00', false),
	(3416, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'spades', 9, 'draw_pile', NULL, 88, '2026-08-04 11:59:56.464826+00', false),
	(3417, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'spades', 8, 'draw_pile', NULL, 89, '2026-08-04 11:59:56.464826+00', false),
	(3418, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'spades', 12, 'draw_pile', NULL, 90, '2026-08-04 11:59:56.464826+00', false),
	(3419, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'clubs', 13, 'draw_pile', NULL, 91, '2026-08-04 11:59:56.464826+00', false),
	(3420, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'spades', 10, 'draw_pile', NULL, 92, '2026-08-04 11:59:56.464826+00', false),
	(3421, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'clubs', 8, 'draw_pile', NULL, 93, '2026-08-04 11:59:56.464826+00', false),
	(3422, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'hearts', 13, 'draw_pile', NULL, 94, '2026-08-04 11:59:56.464826+00', false),
	(3423, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'clubs', 13, 'draw_pile', NULL, 95, '2026-08-04 11:59:56.464826+00', false),
	(3424, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'hearts', 4, 'draw_pile', NULL, 96, '2026-08-04 11:59:56.464826+00', false),
	(3425, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'spades', 12, 'draw_pile', NULL, 97, '2026-08-04 11:59:56.464826+00', false),
	(3426, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'clubs', 5, 'draw_pile', NULL, 98, '2026-08-04 11:59:56.464826+00', false),
	(3427, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'hearts', 10, 'draw_pile', NULL, 99, '2026-08-04 11:59:56.464826+00', false),
	(3428, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'spades', 11, 'draw_pile', NULL, 100, '2026-08-04 11:59:56.464826+00', false),
	(3429, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'hearts', 10, 'draw_pile', NULL, 101, '2026-08-04 11:59:56.464826+00', false),
	(3430, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'clubs', 7, 'draw_pile', NULL, 102, '2026-08-04 11:59:56.464826+00', false),
	(3431, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'spades', 1, 'draw_pile', NULL, 103, '2026-08-04 11:59:56.464826+00', false),
	(3432, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'hearts', 2, 'draw_pile', NULL, 104, '2026-08-04 11:59:56.464826+00', false),
	(3329, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'diamonds', 2, 'player_hand', 101, NULL, '2026-08-04 11:59:56.464826+00', false),
	(3330, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'spades', 11, 'player_hand', 102, NULL, '2026-08-04 11:59:56.464826+00', false),
	(3331, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'clubs', 9, 'player_hand', 101, NULL, '2026-08-04 11:59:56.464826+00', false),
	(3332, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'diamonds', 3, 'player_hand', 102, NULL, '2026-08-04 11:59:56.464826+00', false),
	(3333, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'spades', 2, 'player_hand', 101, NULL, '2026-08-04 11:59:56.464826+00', false),
	(3334, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'spades', 4, 'player_hand', 102, NULL, '2026-08-04 11:59:56.464826+00', false),
	(3335, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'clubs', 3, 'player_hand', 101, NULL, '2026-08-04 11:59:56.464826+00', false),
	(3336, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'hearts', 11, 'player_hand', 102, NULL, '2026-08-04 11:59:56.464826+00', false),
	(3337, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'diamonds', 10, 'player_hand', 101, NULL, '2026-08-04 11:59:56.464826+00', false),
	(3338, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'hearts', 2, 'player_hand', 102, NULL, '2026-08-04 11:59:56.464826+00', false),
	(3669, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'hearts', 7, 'draw_pile', NULL, 29, '2026-08-04 13:36:38.090132+00', false),
	(3340, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'clubs', 5, 'player_hand', 102, NULL, '2026-08-04 11:59:56.464826+00', false),
	(3341, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'hearts', 6, 'player_hand', 101, NULL, '2026-08-04 11:59:56.464826+00', false),
	(3342, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'diamonds', 5, 'player_hand', 102, NULL, '2026-08-04 11:59:56.464826+00', false),
	(3343, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'spades', 5, 'player_hand', 101, NULL, '2026-08-04 11:59:56.464826+00', false),
	(3344, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'hearts', 6, 'player_hand', 102, NULL, '2026-08-04 11:59:56.464826+00', false),
	(3345, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'hearts', 8, 'player_hand', 101, NULL, '2026-08-04 11:59:56.464826+00', false),
	(3346, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'clubs', 10, 'player_hand', 102, NULL, '2026-08-04 11:59:56.464826+00', false),
	(2733, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'spades', 6, 'player_hand', 89, NULL, '2026-08-03 13:39:15.674+00', false),
	(3347, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'spades', 2, 'player_hand', 101, NULL, '2026-08-04 11:59:56.464826+00', false),
	(3348, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'diamonds', 3, 'player_hand', 102, NULL, '2026-08-04 11:59:56.464826+00', false),
	(3349, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'diamonds', 8, 'player_hand', 101, NULL, '2026-08-04 11:59:56.464826+00', false),
	(3670, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'clubs', 2, 'draw_pile', NULL, 30, '2026-08-04 13:36:38.090132+00', false),
	(3671, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'hearts', 4, 'draw_pile', NULL, 31, '2026-08-04 13:36:38.090132+00', false),
	(3352, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'diamonds', 7, 'player_hand', 102, NULL, '2026-08-04 11:59:56.464826+00', false),
	(3353, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'diamonds', 6, 'player_hand', 101, NULL, '2026-08-04 11:59:56.464826+00', false),
	(3354, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'spades', 6, 'player_hand', 102, NULL, '2026-08-04 11:59:56.464826+00', false),
	(3355, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'clubs', 1, 'joker_indicator', NULL, 0, '2026-08-04 11:59:56.464826+00', false),
	(3672, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'clubs', 3, 'draw_pile', NULL, 32, '2026-08-04 13:36:38.090132+00', false),
	(3356, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'spades', 5, 'player_hand', 101, NULL, '2026-08-04 11:59:56.464826+00', false),
	(3350, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'hearts', 13, 'discard_pile', NULL, 2, '2026-08-04 11:59:56.464826+00', false),
	(3351, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 1, 'clubs', 11, 'discard_pile', NULL, 3, '2026-08-04 11:59:56.464826+00', false),
	(4085, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'clubs', 3, 'draw_pile', NULL, 29, '2026-08-05 12:44:01.243215+00', false),
	(4086, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'hearts', 8, 'draw_pile', NULL, 30, '2026-08-05 12:44:01.243215+00', false),
	(4087, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'clubs', 8, 'draw_pile', NULL, 31, '2026-08-05 12:44:01.243215+00', false),
	(4088, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'spades', 13, 'draw_pile', NULL, 32, '2026-08-05 12:44:01.243215+00', false),
	(4089, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'diamonds', 4, 'draw_pile', NULL, 33, '2026-08-05 12:44:01.243215+00', false),
	(4090, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'hearts', 9, 'draw_pile', NULL, 34, '2026-08-05 12:44:01.243215+00', false),
	(4091, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'hearts', 1, 'draw_pile', NULL, 35, '2026-08-05 12:44:01.243215+00', false),
	(4092, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'spades', 2, 'draw_pile', NULL, 36, '2026-08-05 12:44:01.243215+00', false),
	(4093, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'spades', 1, 'draw_pile', NULL, 37, '2026-08-05 12:44:01.243215+00', false),
	(4094, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'spades', 2, 'draw_pile', NULL, 38, '2026-08-05 12:44:01.243215+00', false),
	(4095, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'hearts', 7, 'draw_pile', NULL, 39, '2026-08-05 12:44:01.243215+00', false),
	(4096, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'hearts', 8, 'draw_pile', NULL, 40, '2026-08-05 12:44:01.243215+00', false),
	(4097, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'hearts', 12, 'draw_pile', NULL, 41, '2026-08-05 12:44:01.243215+00', false),
	(4098, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'diamonds', 1, 'draw_pile', NULL, 42, '2026-08-05 12:44:01.243215+00', false),
	(4099, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'clubs', 5, 'draw_pile', NULL, 43, '2026-08-05 12:44:01.243215+00', false),
	(4100, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'diamonds', 13, 'draw_pile', NULL, 44, '2026-08-05 12:44:01.243215+00', false),
	(4101, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'hearts', 2, 'draw_pile', NULL, 45, '2026-08-05 12:44:01.243215+00', false),
	(4102, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'diamonds', 11, 'draw_pile', NULL, 46, '2026-08-05 12:44:01.243215+00', false),
	(4103, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'diamonds', 2, 'draw_pile', NULL, 47, '2026-08-05 12:44:01.243215+00', false),
	(4104, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'diamonds', 3, 'draw_pile', NULL, 48, '2026-08-05 12:44:01.243215+00', false),
	(4105, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'diamonds', 13, 'draw_pile', NULL, 49, '2026-08-05 12:44:01.243215+00', false),
	(4106, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'diamonds', 2, 'draw_pile', NULL, 50, '2026-08-05 12:44:01.243215+00', false),
	(4107, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'diamonds', 7, 'draw_pile', NULL, 51, '2026-08-05 12:44:01.243215+00', false),
	(4108, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'spades', 9, 'draw_pile', NULL, 52, '2026-08-05 12:44:01.243215+00', false),
	(4109, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'clubs', 11, 'draw_pile', NULL, 53, '2026-08-05 12:44:01.243215+00', false),
	(2734, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'spades', 9, 'draw_pile', NULL, 30, '2026-08-03 13:39:15.674+00', false),
	(2735, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'diamonds', 7, 'draw_pile', NULL, 31, '2026-08-03 13:39:15.674+00', false),
	(2736, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'diamonds', 13, 'draw_pile', NULL, 32, '2026-08-03 13:39:15.674+00', false),
	(2737, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'spades', 8, 'draw_pile', NULL, 33, '2026-08-03 13:39:15.674+00', false),
	(2738, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'spades', 1, 'draw_pile', NULL, 34, '2026-08-03 13:39:15.674+00', false),
	(2739, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'hearts', 3, 'draw_pile', NULL, 35, '2026-08-03 13:39:15.674+00', false),
	(2740, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'hearts', 9, 'draw_pile', NULL, 36, '2026-08-03 13:39:15.674+00', false),
	(2741, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'hearts', 13, 'draw_pile', NULL, 37, '2026-08-03 13:39:15.674+00', false),
	(2742, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'diamonds', 2, 'draw_pile', NULL, 38, '2026-08-03 13:39:15.674+00', false),
	(2743, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'hearts', 4, 'draw_pile', NULL, 39, '2026-08-03 13:39:15.674+00', false),
	(2744, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'diamonds', 11, 'draw_pile', NULL, 40, '2026-08-03 13:39:15.674+00', false),
	(2745, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'hearts', 10, 'draw_pile', NULL, 41, '2026-08-03 13:39:15.674+00', false),
	(2746, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'hearts', 9, 'draw_pile', NULL, 42, '2026-08-03 13:39:15.674+00', false),
	(2747, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'diamonds', 5, 'draw_pile', NULL, 43, '2026-08-03 13:39:15.674+00', false),
	(2748, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'hearts', 3, 'draw_pile', NULL, 44, '2026-08-03 13:39:15.674+00', false),
	(2705, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'spades', 9, 'player_hand', 89, NULL, '2026-08-03 13:39:15.674+00', false),
	(2706, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'hearts', 12, 'player_hand', 90, NULL, '2026-08-03 13:39:15.674+00', false),
	(2707, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'hearts', 2, 'player_hand', 89, NULL, '2026-08-03 13:39:15.674+00', false),
	(2749, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'clubs', 6, 'draw_pile', NULL, 45, '2026-08-03 13:39:15.674+00', false),
	(2750, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'clubs', 7, 'draw_pile', NULL, 46, '2026-08-03 13:39:15.674+00', false),
	(2751, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'spades', 12, 'draw_pile', NULL, 47, '2026-08-03 13:39:15.674+00', false),
	(2752, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'spades', 11, 'draw_pile', NULL, 48, '2026-08-03 13:39:15.674+00', false),
	(2753, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'spades', 10, 'draw_pile', NULL, 49, '2026-08-03 13:39:15.674+00', false),
	(2754, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'spades', 4, 'draw_pile', NULL, 50, '2026-08-03 13:39:15.674+00', false),
	(2755, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'diamonds', 10, 'draw_pile', NULL, 51, '2026-08-03 13:39:15.674+00', false),
	(2756, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'clubs', 8, 'draw_pile', NULL, 52, '2026-08-03 13:39:15.674+00', false),
	(2757, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'hearts', 5, 'draw_pile', NULL, 53, '2026-08-03 13:39:15.674+00', false),
	(2758, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'diamonds', 13, 'draw_pile', NULL, 54, '2026-08-03 13:39:15.674+00', false),
	(2759, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'hearts', 4, 'draw_pile', NULL, 55, '2026-08-03 13:39:15.674+00', false),
	(2760, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'spades', 7, 'draw_pile', NULL, 56, '2026-08-03 13:39:15.674+00', false),
	(2761, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'hearts', 12, 'draw_pile', NULL, 57, '2026-08-03 13:39:15.674+00', false),
	(2762, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'clubs', 5, 'draw_pile', NULL, 58, '2026-08-03 13:39:15.674+00', false),
	(2763, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'clubs', 10, 'draw_pile', NULL, 59, '2026-08-03 13:39:15.674+00', false),
	(2764, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'hearts', 10, 'draw_pile', NULL, 60, '2026-08-03 13:39:15.674+00', false),
	(2765, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'diamonds', 8, 'draw_pile', NULL, 61, '2026-08-03 13:39:15.674+00', false),
	(2766, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'hearts', 8, 'draw_pile', NULL, 62, '2026-08-03 13:39:15.674+00', false),
	(2767, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'hearts', 2, 'draw_pile', NULL, 63, '2026-08-03 13:39:15.674+00', false),
	(2768, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'clubs', 11, 'draw_pile', NULL, 64, '2026-08-03 13:39:15.674+00', false),
	(2769, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'spades', 2, 'draw_pile', NULL, 65, '2026-08-03 13:39:15.674+00', false),
	(2770, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'clubs', 12, 'draw_pile', NULL, 66, '2026-08-03 13:39:15.674+00', false),
	(2771, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'spades', 3, 'draw_pile', NULL, 67, '2026-08-03 13:39:15.674+00', false),
	(2772, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'hearts', 5, 'draw_pile', NULL, 68, '2026-08-03 13:39:15.674+00', false),
	(2773, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'hearts', 6, 'draw_pile', NULL, 69, '2026-08-03 13:39:15.674+00', false),
	(2774, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'diamonds', 6, 'draw_pile', NULL, 70, '2026-08-03 13:39:15.674+00', false),
	(2775, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'clubs', 11, 'draw_pile', NULL, 71, '2026-08-03 13:39:15.674+00', false),
	(2776, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'spades', 2, 'draw_pile', NULL, 72, '2026-08-03 13:39:15.674+00', false),
	(2777, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'clubs', 9, 'draw_pile', NULL, 73, '2026-08-03 13:39:15.674+00', false),
	(2778, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'hearts', 11, 'draw_pile', NULL, 74, '2026-08-03 13:39:15.674+00', false),
	(2779, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'clubs', 1, 'draw_pile', NULL, 75, '2026-08-03 13:39:15.674+00', false),
	(2780, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'hearts', 8, 'draw_pile', NULL, 76, '2026-08-03 13:39:15.674+00', false),
	(2781, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'spades', 5, 'draw_pile', NULL, 77, '2026-08-03 13:39:15.674+00', false),
	(2782, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'hearts', 1, 'draw_pile', NULL, 78, '2026-08-03 13:39:15.674+00', false),
	(2783, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'spades', 6, 'draw_pile', NULL, 79, '2026-08-03 13:39:15.674+00', false),
	(2784, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'clubs', 2, 'draw_pile', NULL, 80, '2026-08-03 13:39:15.674+00', false),
	(2785, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'spades', 13, 'draw_pile', NULL, 81, '2026-08-03 13:39:15.674+00', false),
	(2786, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'diamonds', 4, 'draw_pile', NULL, 82, '2026-08-03 13:39:15.674+00', false),
	(2787, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'spades', 3, 'draw_pile', NULL, 83, '2026-08-03 13:39:15.674+00', false),
	(2788, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'spades', 7, 'draw_pile', NULL, 84, '2026-08-03 13:39:15.674+00', false),
	(2789, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'diamonds', 9, 'draw_pile', NULL, 85, '2026-08-03 13:39:15.674+00', false),
	(2790, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'spades', 13, 'draw_pile', NULL, 86, '2026-08-03 13:39:15.674+00', false),
	(2791, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'diamonds', 5, 'draw_pile', NULL, 87, '2026-08-03 13:39:15.674+00', false),
	(2792, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'clubs', 8, 'draw_pile', NULL, 88, '2026-08-03 13:39:15.674+00', false),
	(2793, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'diamonds', 11, 'draw_pile', NULL, 89, '2026-08-03 13:39:15.674+00', false),
	(2794, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'hearts', 1, 'draw_pile', NULL, 90, '2026-08-03 13:39:15.674+00', false),
	(2795, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'clubs', 13, 'draw_pile', NULL, 91, '2026-08-03 13:39:15.674+00', false),
	(2796, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'clubs', 13, 'draw_pile', NULL, 92, '2026-08-03 13:39:15.674+00', false),
	(2797, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'clubs', 12, 'draw_pile', NULL, 93, '2026-08-03 13:39:15.674+00', false),
	(2798, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'diamonds', 1, 'draw_pile', NULL, 94, '2026-08-03 13:39:15.674+00', false),
	(2799, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'diamonds', 4, 'draw_pile', NULL, 95, '2026-08-03 13:39:15.674+00', false),
	(2800, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'diamonds', 10, 'draw_pile', NULL, 96, '2026-08-03 13:39:15.674+00', false),
	(2801, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'diamonds', 3, 'draw_pile', NULL, 97, '2026-08-03 13:39:15.674+00', false),
	(2802, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'hearts', 7, 'draw_pile', NULL, 98, '2026-08-03 13:39:15.674+00', false),
	(2803, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'clubs', 10, 'draw_pile', NULL, 99, '2026-08-03 13:39:15.674+00', false),
	(2804, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'spades', 5, 'draw_pile', NULL, 100, '2026-08-03 13:39:15.674+00', false),
	(2805, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'diamonds', 3, 'draw_pile', NULL, 101, '2026-08-03 13:39:15.674+00', false),
	(2806, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'clubs', 1, 'draw_pile', NULL, 102, '2026-08-03 13:39:15.674+00', false),
	(2807, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'clubs', 5, 'draw_pile', NULL, 103, '2026-08-03 13:39:15.674+00', false),
	(2808, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'spades', 4, 'draw_pile', NULL, 104, '2026-08-03 13:39:15.674+00', false),
	(2708, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'spades', 10, 'player_hand', 90, NULL, '2026-08-03 13:39:15.674+00', false),
	(2709, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'hearts', 7, 'player_hand', 89, NULL, '2026-08-03 13:39:15.674+00', false),
	(2710, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'clubs', 4, 'player_hand', 90, NULL, '2026-08-03 13:39:15.674+00', false),
	(2711, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'clubs', 6, 'player_hand', 89, NULL, '2026-08-03 13:39:15.674+00', false),
	(2712, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'clubs', 3, 'player_hand', 90, NULL, '2026-08-03 13:39:15.674+00', false),
	(2713, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'diamonds', 7, 'player_hand', 89, NULL, '2026-08-03 13:39:15.674+00', false),
	(2714, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'hearts', 11, 'player_hand', 90, NULL, '2026-08-03 13:39:15.674+00', false),
	(2715, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'clubs', 7, 'player_hand', 89, NULL, '2026-08-03 13:39:15.674+00', false),
	(2716, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'clubs', 3, 'player_hand', 90, NULL, '2026-08-03 13:39:15.674+00', false),
	(2717, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'hearts', 13, 'player_hand', 89, NULL, '2026-08-03 13:39:15.674+00', false),
	(2718, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'clubs', 4, 'player_hand', 90, NULL, '2026-08-03 13:39:15.674+00', false),
	(2719, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'spades', 1, 'player_hand', 89, NULL, '2026-08-03 13:39:15.674+00', false),
	(2720, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'diamonds', 6, 'player_hand', 90, NULL, '2026-08-03 13:39:15.674+00', false),
	(2721, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'diamonds', 2, 'player_hand', 89, NULL, '2026-08-03 13:39:15.674+00', false),
	(2722, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'diamonds', 9, 'player_hand', 90, NULL, '2026-08-03 13:39:15.674+00', false),
	(2723, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'diamonds', 1, 'player_hand', 89, NULL, '2026-08-03 13:39:15.674+00', false),
	(2724, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'spades', 8, 'player_hand', 90, NULL, '2026-08-03 13:39:15.674+00', false),
	(2725, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'diamonds', 12, 'player_hand', 89, NULL, '2026-08-03 13:39:15.674+00', false),
	(2726, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'diamonds', 12, 'player_hand', 90, NULL, '2026-08-03 13:39:15.674+00', false),
	(2727, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'diamonds', 8, 'player_hand', 89, NULL, '2026-08-03 13:39:15.674+00', false),
	(2728, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'clubs', 2, 'player_hand', 90, NULL, '2026-08-03 13:39:15.674+00', false),
	(2729, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'spades', 11, 'player_hand', 89, NULL, '2026-08-03 13:39:15.674+00', false),
	(2730, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'clubs', 9, 'player_hand', 90, NULL, '2026-08-03 13:39:15.674+00', false),
	(2731, 'ebc89595-240d-431b-925f-7d2dd4101306', 1, 'spades', 12, 'joker_indicator', NULL, 0, '2026-08-03 13:39:15.674+00', false),
	(2732, 'ebc89595-240d-431b-925f-7d2dd4101306', 2, 'hearts', 6, 'discard_pile', NULL, 0, '2026-08-03 13:39:15.674+00', false),
	(3339, '60ea0483-62d6-43fb-a51e-4e11c03406fd', 2, 'clubs', 1, 'discard_pile', NULL, 1, '2026-08-04 11:59:56.464826+00', false),
	(4110, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'clubs', 2, 'draw_pile', NULL, 54, '2026-08-05 12:44:01.243215+00', false),
	(4111, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'clubs', 3, 'draw_pile', NULL, 55, '2026-08-05 12:44:01.243215+00', false),
	(4112, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'diamonds', 6, 'draw_pile', NULL, 56, '2026-08-05 12:44:01.243215+00', false),
	(4113, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'clubs', 2, 'draw_pile', NULL, 57, '2026-08-05 12:44:01.243215+00', false),
	(4114, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'hearts', 4, 'draw_pile', NULL, 58, '2026-08-05 12:44:01.243215+00', false),
	(4115, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'spades', 1, 'draw_pile', NULL, 59, '2026-08-05 12:44:01.243215+00', false),
	(4116, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'clubs', 7, 'draw_pile', NULL, 60, '2026-08-05 12:44:01.243215+00', false),
	(4117, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'clubs', 12, 'draw_pile', NULL, 61, '2026-08-05 12:44:01.243215+00', false),
	(4118, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'clubs', 12, 'draw_pile', NULL, 62, '2026-08-05 12:44:01.243215+00', false),
	(4119, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'clubs', 13, 'draw_pile', NULL, 63, '2026-08-05 12:44:01.243215+00', false),
	(4120, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'hearts', 2, 'draw_pile', NULL, 64, '2026-08-05 12:44:01.243215+00', false),
	(4121, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'spades', 13, 'draw_pile', NULL, 65, '2026-08-05 12:44:01.243215+00', false),
	(4122, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'diamonds', 8, 'draw_pile', NULL, 66, '2026-08-05 12:44:01.243215+00', false),
	(4123, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'diamonds', 5, 'draw_pile', NULL, 67, '2026-08-05 12:44:01.243215+00', false),
	(4124, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'spades', 9, 'draw_pile', NULL, 68, '2026-08-05 12:44:01.243215+00', false),
	(4125, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'spades', 4, 'draw_pile', NULL, 69, '2026-08-05 12:44:01.243215+00', false),
	(4126, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'clubs', 9, 'draw_pile', NULL, 70, '2026-08-05 12:44:01.243215+00', false),
	(4127, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'diamonds', 7, 'draw_pile', NULL, 71, '2026-08-05 12:44:01.243215+00', false),
	(4128, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'hearts', 9, 'draw_pile', NULL, 72, '2026-08-05 12:44:01.243215+00', false),
	(4129, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'hearts', 11, 'draw_pile', NULL, 73, '2026-08-05 12:44:01.243215+00', false),
	(4130, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'hearts', 13, 'draw_pile', NULL, 74, '2026-08-05 12:44:01.243215+00', false),
	(4131, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'clubs', 6, 'draw_pile', NULL, 75, '2026-08-05 12:44:01.243215+00', false),
	(4132, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'hearts', 6, 'draw_pile', NULL, 76, '2026-08-05 12:44:01.243215+00', false),
	(4133, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'clubs', 4, 'draw_pile', NULL, 77, '2026-08-05 12:44:01.243215+00', false),
	(4134, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'hearts', 1, 'draw_pile', NULL, 78, '2026-08-05 12:44:01.243215+00', false),
	(4135, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'hearts', 5, 'draw_pile', NULL, 79, '2026-08-05 12:44:01.243215+00', false),
	(4136, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'hearts', 11, 'draw_pile', NULL, 80, '2026-08-05 12:44:01.243215+00', false),
	(4137, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'hearts', 5, 'draw_pile', NULL, 81, '2026-08-05 12:44:01.243215+00', false),
	(4138, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'hearts', 7, 'draw_pile', NULL, 82, '2026-08-05 12:44:01.243215+00', false),
	(4139, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'hearts', 6, 'draw_pile', NULL, 83, '2026-08-05 12:44:01.243215+00', false),
	(4140, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'spades', 3, 'draw_pile', NULL, 84, '2026-08-05 12:44:01.243215+00', false),
	(4141, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'spades', 12, 'draw_pile', NULL, 85, '2026-08-05 12:44:01.243215+00', false),
	(3673, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'diamonds', 11, 'draw_pile', NULL, 33, '2026-08-04 13:36:38.090132+00', false),
	(3674, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'diamonds', 11, 'draw_pile', NULL, 34, '2026-08-04 13:36:38.090132+00', false),
	(3675, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'spades', 2, 'draw_pile', NULL, 35, '2026-08-04 13:36:38.090132+00', false),
	(3676, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'hearts', 13, 'draw_pile', NULL, 36, '2026-08-04 13:36:38.090132+00', false),
	(3677, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'spades', 1, 'draw_pile', NULL, 37, '2026-08-04 13:36:38.090132+00', false),
	(3678, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'diamonds', 2, 'draw_pile', NULL, 38, '2026-08-04 13:36:38.090132+00', false),
	(3679, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'hearts', 1, 'draw_pile', NULL, 39, '2026-08-04 13:36:38.090132+00', false),
	(3680, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'clubs', 6, 'draw_pile', NULL, 40, '2026-08-04 13:36:38.090132+00', false),
	(3681, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'diamonds', 4, 'draw_pile', NULL, 41, '2026-08-04 13:36:38.090132+00', false),
	(3682, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'hearts', 9, 'draw_pile', NULL, 42, '2026-08-04 13:36:38.090132+00', false),
	(3683, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'spades', 9, 'draw_pile', NULL, 43, '2026-08-04 13:36:38.090132+00', false),
	(3684, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'spades', 12, 'draw_pile', NULL, 44, '2026-08-04 13:36:38.090132+00', false),
	(3685, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'diamonds', 8, 'draw_pile', NULL, 45, '2026-08-04 13:36:38.090132+00', false),
	(3686, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'hearts', 3, 'draw_pile', NULL, 46, '2026-08-04 13:36:38.090132+00', false),
	(3687, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'diamonds', 6, 'draw_pile', NULL, 47, '2026-08-04 13:36:38.090132+00', false),
	(3688, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'diamonds', 5, 'draw_pile', NULL, 48, '2026-08-04 13:36:38.090132+00', false),
	(3689, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'hearts', 10, 'draw_pile', NULL, 49, '2026-08-04 13:36:38.090132+00', false),
	(3690, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'hearts', 13, 'draw_pile', NULL, 50, '2026-08-04 13:36:38.090132+00', false),
	(3691, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'diamonds', 13, 'draw_pile', NULL, 51, '2026-08-04 13:36:38.090132+00', false),
	(3692, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'clubs', 10, 'draw_pile', NULL, 52, '2026-08-04 13:36:38.090132+00', false),
	(3693, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'clubs', 8, 'draw_pile', NULL, 53, '2026-08-04 13:36:38.090132+00', false),
	(3694, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'diamonds', 13, 'draw_pile', NULL, 54, '2026-08-04 13:36:38.090132+00', false),
	(3695, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'diamonds', 1, 'draw_pile', NULL, 55, '2026-08-04 13:36:38.090132+00', false),
	(3696, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'clubs', 11, 'draw_pile', NULL, 56, '2026-08-04 13:36:38.090132+00', false),
	(3697, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'diamonds', 7, 'draw_pile', NULL, 57, '2026-08-04 13:36:38.090132+00', false),
	(3698, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'diamonds', 10, 'draw_pile', NULL, 58, '2026-08-04 13:36:38.090132+00', false),
	(3699, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'diamonds', 9, 'draw_pile', NULL, 59, '2026-08-04 13:36:38.090132+00', false),
	(3700, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'clubs', 11, 'draw_pile', NULL, 60, '2026-08-04 13:36:38.090132+00', false),
	(4142, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'spades', 5, 'draw_pile', NULL, 86, '2026-08-05 12:44:01.243215+00', false),
	(4143, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'hearts', 3, 'draw_pile', NULL, 87, '2026-08-05 12:44:01.243215+00', false),
	(4144, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'clubs', 5, 'draw_pile', NULL, 88, '2026-08-05 12:44:01.243215+00', false),
	(4145, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'spades', 7, 'draw_pile', NULL, 89, '2026-08-05 12:44:01.243215+00', false),
	(4146, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'hearts', 10, 'draw_pile', NULL, 90, '2026-08-05 12:44:01.243215+00', false),
	(4147, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'clubs', 9, 'draw_pile', NULL, 91, '2026-08-05 12:44:01.243215+00', false),
	(4148, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'diamonds', 10, 'draw_pile', NULL, 92, '2026-08-05 12:44:01.243215+00', false),
	(4149, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'spades', 6, 'draw_pile', NULL, 93, '2026-08-05 12:44:01.243215+00', false),
	(4150, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'clubs', 6, 'draw_pile', NULL, 94, '2026-08-05 12:44:01.243215+00', false),
	(4151, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'diamonds', 3, 'draw_pile', NULL, 95, '2026-08-05 12:44:01.243215+00', false),
	(4152, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'spades', 11, 'draw_pile', NULL, 96, '2026-08-05 12:44:01.243215+00', false),
	(4153, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'diamonds', 5, 'draw_pile', NULL, 97, '2026-08-05 12:44:01.243215+00', false),
	(4154, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'spades', 8, 'draw_pile', NULL, 98, '2026-08-05 12:44:01.243215+00', false),
	(4155, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'clubs', 4, 'draw_pile', NULL, 99, '2026-08-05 12:44:01.243215+00', false),
	(4156, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'clubs', 11, 'draw_pile', NULL, 100, '2026-08-05 12:44:01.243215+00', false),
	(4157, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'spades', 12, 'draw_pile', NULL, 101, '2026-08-05 12:44:01.243215+00', false),
	(4158, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'clubs', 8, 'draw_pile', NULL, 102, '2026-08-05 12:44:01.243215+00', false),
	(4159, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'spades', 10, 'draw_pile', NULL, 103, '2026-08-05 12:44:01.243215+00', false),
	(4160, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'diamonds', 6, 'draw_pile', NULL, 104, '2026-08-05 12:44:01.243215+00', false),
	(4057, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'spades', 5, 'player_hand', 115, 0, '2026-08-05 12:44:01.243215+00', false),
	(4058, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'diamonds', 8, 'player_hand', 116, 0, '2026-08-05 12:44:01.243215+00', false),
	(4059, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'spades', 8, 'player_hand', 115, 1, '2026-08-05 12:44:01.243215+00', false),
	(4060, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'spades', 10, 'player_hand', 116, 1, '2026-08-05 12:44:01.243215+00', false),
	(4061, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'clubs', 10, 'player_hand', 115, 2, '2026-08-05 12:44:01.243215+00', false),
	(4062, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'hearts', 12, 'player_hand', 116, 2, '2026-08-05 12:44:01.243215+00', false),
	(4063, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'diamonds', 11, 'player_hand', 115, 3, '2026-08-05 12:44:01.243215+00', false),
	(4064, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'clubs', 1, 'player_hand', 116, 3, '2026-08-05 12:44:01.243215+00', false),
	(4065, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'spades', 11, 'player_hand', 115, 4, '2026-08-05 12:44:01.243215+00', false),
	(4066, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'diamonds', 10, 'player_hand', 116, 4, '2026-08-05 12:44:01.243215+00', false),
	(4067, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'hearts', 10, 'player_hand', 115, 5, '2026-08-05 12:44:01.243215+00', false),
	(4068, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'spades', 7, 'player_hand', 116, 5, '2026-08-05 12:44:01.243215+00', false),
	(4069, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'spades', 6, 'player_hand', 115, 6, '2026-08-05 12:44:01.243215+00', false),
	(4070, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'diamonds', 12, 'player_hand', 116, 6, '2026-08-05 12:44:01.243215+00', false),
	(4071, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'diamonds', 12, 'player_hand', 115, 7, '2026-08-05 12:44:01.243215+00', false),
	(4072, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'hearts', 3, 'player_hand', 116, 7, '2026-08-05 12:44:01.243215+00', false),
	(4073, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'diamonds', 4, 'player_hand', 115, 8, '2026-08-05 12:44:01.243215+00', false),
	(4074, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'hearts', 13, 'player_hand', 116, 8, '2026-08-05 12:44:01.243215+00', false),
	(4075, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'clubs', 13, 'player_hand', 115, 9, '2026-08-05 12:44:01.243215+00', false),
	(4076, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'diamonds', 9, 'player_hand', 116, 9, '2026-08-05 12:44:01.243215+00', false),
	(4077, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'hearts', 4, 'player_hand', 115, 10, '2026-08-05 12:44:01.243215+00', false),
	(4078, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'spades', 3, 'player_hand', 116, 10, '2026-08-05 12:44:01.243215+00', false),
	(4079, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'clubs', 10, 'player_hand', 115, 11, '2026-08-05 12:44:01.243215+00', false),
	(4080, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'spades', 4, 'player_hand', 116, 11, '2026-08-05 12:44:01.243215+00', false),
	(4081, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'diamonds', 9, 'player_hand', 115, 12, '2026-08-05 12:44:01.243215+00', false),
	(4082, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 1, 'diamonds', 1, 'player_hand', 116, 12, '2026-08-05 12:44:01.243215+00', false),
	(4083, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'clubs', 1, 'joker_indicator', NULL, 0, '2026-08-05 12:44:01.243215+00', false),
	(4084, '079d27e1-c4e5-4f6d-8a2c-e6f1e650d7c6', 2, 'clubs', 7, 'discard_pile', NULL, 0, '2026-08-05 12:44:01.243215+00', false),
	(4398, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'spades', 9, 'draw_pile', NULL, 30, '2026-08-11 10:57:16.546998+00', false),
	(4399, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'spades', 13, 'draw_pile', NULL, 31, '2026-08-11 10:57:16.546998+00', false),
	(4400, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'clubs', 2, 'draw_pile', NULL, 32, '2026-08-11 10:57:16.546998+00', false),
	(4401, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'diamonds', 6, 'draw_pile', NULL, 33, '2026-08-11 10:57:16.546998+00', false),
	(4402, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'diamonds', 6, 'draw_pile', NULL, 34, '2026-08-11 10:57:16.546998+00', false),
	(4403, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'hearts', 2, 'draw_pile', NULL, 35, '2026-08-11 10:57:16.546998+00', false),
	(4404, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'hearts', 6, 'draw_pile', NULL, 36, '2026-08-11 10:57:16.546998+00', false),
	(4405, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'clubs', 4, 'draw_pile', NULL, 37, '2026-08-11 10:57:16.546998+00', false),
	(4406, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'clubs', 7, 'draw_pile', NULL, 38, '2026-08-11 10:57:16.546998+00', false),
	(4407, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'hearts', 1, 'draw_pile', NULL, 39, '2026-08-11 10:57:16.546998+00', false),
	(4408, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'hearts', 3, 'draw_pile', NULL, 40, '2026-08-11 10:57:16.546998+00', false),
	(4409, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'diamonds', 9, 'draw_pile', NULL, 41, '2026-08-11 10:57:16.546998+00', false),
	(4410, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'hearts', 7, 'draw_pile', NULL, 42, '2026-08-11 10:57:16.546998+00', false),
	(4411, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'spades', 12, 'draw_pile', NULL, 43, '2026-08-11 10:57:16.546998+00', false),
	(4412, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'diamonds', 1, 'draw_pile', NULL, 44, '2026-08-11 10:57:16.546998+00', false),
	(4413, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'hearts', 5, 'draw_pile', NULL, 45, '2026-08-11 10:57:16.546998+00', false),
	(4414, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'clubs', 5, 'draw_pile', NULL, 46, '2026-08-11 10:57:16.546998+00', false),
	(4415, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'spades', 4, 'draw_pile', NULL, 47, '2026-08-11 10:57:16.546998+00', false),
	(4416, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'spades', 6, 'draw_pile', NULL, 48, '2026-08-11 10:57:16.546998+00', false),
	(4417, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'hearts', 10, 'draw_pile', NULL, 49, '2026-08-11 10:57:16.546998+00', false),
	(4418, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'hearts', 9, 'draw_pile', NULL, 50, '2026-08-11 10:57:16.546998+00', false),
	(4419, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'hearts', 4, 'draw_pile', NULL, 51, '2026-08-11 10:57:16.546998+00', false),
	(4420, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'diamonds', 5, 'draw_pile', NULL, 52, '2026-08-11 10:57:16.546998+00', false),
	(4421, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'clubs', 9, 'draw_pile', NULL, 53, '2026-08-11 10:57:16.546998+00', false),
	(4422, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'diamonds', 7, 'draw_pile', NULL, 54, '2026-08-11 10:57:16.546998+00', false),
	(4423, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'clubs', 7, 'draw_pile', NULL, 55, '2026-08-11 10:57:16.546998+00', false),
	(4424, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'spades', 1, 'draw_pile', NULL, 56, '2026-08-11 10:57:16.546998+00', false),
	(4425, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'spades', 10, 'draw_pile', NULL, 57, '2026-08-11 10:57:16.546998+00', false),
	(4426, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'spades', 2, 'draw_pile', NULL, 58, '2026-08-11 10:57:16.546998+00', false),
	(4427, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'spades', 6, 'draw_pile', NULL, 59, '2026-08-11 10:57:16.546998+00', false),
	(4428, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'spades', 7, 'draw_pile', NULL, 60, '2026-08-11 10:57:16.546998+00', false),
	(4429, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'spades', 7, 'draw_pile', NULL, 61, '2026-08-11 10:57:16.546998+00', false),
	(3701, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'diamonds', 3, 'draw_pile', NULL, 61, '2026-08-04 13:36:38.090132+00', false),
	(3702, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'hearts', 3, 'draw_pile', NULL, 62, '2026-08-04 13:36:38.090132+00', false),
	(4430, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'diamonds', 2, 'draw_pile', NULL, 62, '2026-08-11 10:57:16.546998+00', false),
	(3703, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'diamonds', 8, 'draw_pile', NULL, 63, '2026-08-04 13:36:38.090132+00', false),
	(4431, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'clubs', 6, 'draw_pile', NULL, 63, '2026-08-11 10:57:16.546998+00', false),
	(4432, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'diamonds', 12, 'draw_pile', NULL, 64, '2026-08-11 10:57:16.546998+00', false),
	(3704, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'diamonds', 12, 'draw_pile', NULL, 64, '2026-08-04 13:36:38.090132+00', false),
	(4433, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'hearts', 2, 'draw_pile', NULL, 65, '2026-08-11 10:57:16.546998+00', false),
	(4434, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'hearts', 13, 'draw_pile', NULL, 66, '2026-08-11 10:57:16.546998+00', false),
	(4435, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'spades', 10, 'draw_pile', NULL, 67, '2026-08-11 10:57:16.546998+00', false),
	(3705, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'hearts', 4, 'draw_pile', NULL, 65, '2026-08-04 13:36:38.090132+00', false),
	(4436, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'diamonds', 12, 'draw_pile', NULL, 68, '2026-08-11 10:57:16.546998+00', false),
	(3706, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'diamonds', 1, 'draw_pile', NULL, 66, '2026-08-04 13:36:38.090132+00', false),
	(3707, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'hearts', 11, 'draw_pile', NULL, 67, '2026-08-04 13:36:38.090132+00', false),
	(4437, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'hearts', 12, 'draw_pile', NULL, 69, '2026-08-11 10:57:16.546998+00', false),
	(3708, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'spades', 8, 'draw_pile', NULL, 68, '2026-08-04 13:36:38.090132+00', false),
	(3709, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'hearts', 8, 'draw_pile', NULL, 69, '2026-08-04 13:36:38.090132+00', false),
	(4438, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'clubs', 1, 'draw_pile', NULL, 70, '2026-08-11 10:57:16.546998+00', false),
	(3710, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'clubs', 4, 'draw_pile', NULL, 70, '2026-08-04 13:36:38.090132+00', false),
	(3711, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'clubs', 10, 'draw_pile', NULL, 71, '2026-08-04 13:36:38.090132+00', false),
	(4439, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'diamonds', 11, 'draw_pile', NULL, 71, '2026-08-11 10:57:16.546998+00', false),
	(3712, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'hearts', 2, 'draw_pile', NULL, 72, '2026-08-04 13:36:38.090132+00', false),
	(3713, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'clubs', 5, 'draw_pile', NULL, 73, '2026-08-04 13:36:38.090132+00', false),
	(4440, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'clubs', 8, 'draw_pile', NULL, 72, '2026-08-11 10:57:16.546998+00', false),
	(3714, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'hearts', 2, 'draw_pile', NULL, 74, '2026-08-04 13:36:38.090132+00', false),
	(3715, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'spades', 10, 'draw_pile', NULL, 75, '2026-08-04 13:36:38.090132+00', false),
	(3716, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'clubs', 13, 'draw_pile', NULL, 76, '2026-08-04 13:36:38.090132+00', false),
	(3717, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'clubs', 13, 'draw_pile', NULL, 77, '2026-08-04 13:36:38.090132+00', false),
	(3718, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'diamonds', 3, 'draw_pile', NULL, 78, '2026-08-04 13:36:38.090132+00', false),
	(3719, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'diamonds', 10, 'draw_pile', NULL, 79, '2026-08-04 13:36:38.090132+00', false),
	(3720, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'clubs', 7, 'draw_pile', NULL, 80, '2026-08-04 13:36:38.090132+00', false),
	(3721, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'spades', 7, 'draw_pile', NULL, 81, '2026-08-04 13:36:38.090132+00', false),
	(3722, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'clubs', 9, 'draw_pile', NULL, 82, '2026-08-04 13:36:38.090132+00', false),
	(3723, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'spades', 13, 'draw_pile', NULL, 83, '2026-08-04 13:36:38.090132+00', false),
	(3724, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'diamonds', 9, 'draw_pile', NULL, 84, '2026-08-04 13:36:38.090132+00', false),
	(3725, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'clubs', 1, 'draw_pile', NULL, 85, '2026-08-04 13:36:38.090132+00', false),
	(3726, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'hearts', 1, 'draw_pile', NULL, 86, '2026-08-04 13:36:38.090132+00', false),
	(3727, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'clubs', 4, 'draw_pile', NULL, 87, '2026-08-04 13:36:38.090132+00', false),
	(3728, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'diamonds', 7, 'draw_pile', NULL, 88, '2026-08-04 13:36:38.090132+00', false),
	(3729, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'spades', 7, 'draw_pile', NULL, 89, '2026-08-04 13:36:38.090132+00', false),
	(3730, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'clubs', 12, 'draw_pile', NULL, 90, '2026-08-04 13:36:38.090132+00', false),
	(3731, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'clubs', 9, 'draw_pile', NULL, 91, '2026-08-04 13:36:38.090132+00', false),
	(3732, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'hearts', 5, 'draw_pile', NULL, 92, '2026-08-04 13:36:38.090132+00', false),
	(3733, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'spades', 2, 'draw_pile', NULL, 93, '2026-08-04 13:36:38.090132+00', false),
	(3734, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'diamonds', 6, 'draw_pile', NULL, 94, '2026-08-04 13:36:38.090132+00', false),
	(3735, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'spades', 6, 'draw_pile', NULL, 95, '2026-08-04 13:36:38.090132+00', false),
	(3736, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'diamonds', 5, 'draw_pile', NULL, 96, '2026-08-04 13:36:38.090132+00', false),
	(3737, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'hearts', 9, 'draw_pile', NULL, 97, '2026-08-04 13:36:38.090132+00', false),
	(3738, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'hearts', 12, 'draw_pile', NULL, 98, '2026-08-04 13:36:38.090132+00', false),
	(3739, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'diamonds', 2, 'draw_pile', NULL, 99, '2026-08-04 13:36:38.090132+00', false),
	(3740, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'clubs', 8, 'draw_pile', NULL, 100, '2026-08-04 13:36:38.090132+00', false),
	(3741, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'spades', 8, 'draw_pile', NULL, 101, '2026-08-04 13:36:38.090132+00', false),
	(3742, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'clubs', 12, 'draw_pile', NULL, 102, '2026-08-04 13:36:38.090132+00', false),
	(3743, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'spades', 11, 'draw_pile', NULL, 103, '2026-08-04 13:36:38.090132+00', false),
	(3744, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'spades', 9, 'draw_pile', NULL, 104, '2026-08-04 13:36:38.090132+00', false),
	(4441, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'diamonds', 2, 'draw_pile', NULL, 73, '2026-08-11 10:57:16.546998+00', false),
	(3642, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'hearts', 10, 'player_hand', 108, NULL, '2026-08-04 13:36:38.090132+00', false),
	(4442, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'diamonds', 1, 'draw_pile', NULL, 74, '2026-08-11 10:57:16.546998+00', false),
	(3644, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'hearts', 8, 'player_hand', 108, NULL, '2026-08-04 13:36:38.090132+00', false),
	(4443, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'diamonds', 4, 'draw_pile', NULL, 75, '2026-08-11 10:57:16.546998+00', false),
	(4444, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'spades', 5, 'draw_pile', NULL, 76, '2026-08-11 10:57:16.546998+00', false),
	(3646, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'clubs', 1, 'player_hand', 108, NULL, '2026-08-04 13:36:38.090132+00', false),
	(4445, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'spades', 13, 'draw_pile', NULL, 77, '2026-08-11 10:57:16.546998+00', false),
	(3648, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'clubs', 7, 'player_hand', 108, NULL, '2026-08-04 13:36:38.090132+00', false),
	(4446, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'clubs', 2, 'draw_pile', NULL, 78, '2026-08-11 10:57:16.546998+00', false),
	(3650, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'spades', 13, 'player_hand', 108, NULL, '2026-08-04 13:36:38.090132+00', false),
	(4447, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'hearts', 8, 'draw_pile', NULL, 79, '2026-08-11 10:57:16.546998+00', false),
	(3652, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'spades', 10, 'player_hand', 108, NULL, '2026-08-04 13:36:38.090132+00', false),
	(4448, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'spades', 8, 'draw_pile', NULL, 80, '2026-08-11 10:57:16.546998+00', false),
	(3654, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'spades', 4, 'player_hand', 108, NULL, '2026-08-04 13:36:38.090132+00', false),
	(4449, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'hearts', 4, 'draw_pile', NULL, 81, '2026-08-11 10:57:16.546998+00', false),
	(3656, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'spades', 1, 'player_hand', 108, NULL, '2026-08-04 13:36:38.090132+00', false),
	(4450, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'hearts', 10, 'draw_pile', NULL, 82, '2026-08-11 10:57:16.546998+00', false),
	(3658, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'diamonds', 4, 'player_hand', 108, NULL, '2026-08-04 13:36:38.090132+00', false),
	(4451, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'hearts', 11, 'draw_pile', NULL, 83, '2026-08-11 10:57:16.546998+00', false),
	(3660, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'spades', 6, 'player_hand', 108, NULL, '2026-08-04 13:36:38.090132+00', false),
	(4452, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'diamonds', 3, 'draw_pile', NULL, 84, '2026-08-11 10:57:16.546998+00', false),
	(3662, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'spades', 5, 'player_hand', 108, NULL, '2026-08-04 13:36:38.090132+00', false),
	(4453, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'spades', 3, 'draw_pile', NULL, 85, '2026-08-11 10:57:16.546998+00', false),
	(3664, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'clubs', 6, 'player_hand', 108, NULL, '2026-08-04 13:36:38.090132+00', false),
	(4454, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'diamonds', 4, 'draw_pile', NULL, 86, '2026-08-11 10:57:16.546998+00', false),
	(3666, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'clubs', 3, 'player_hand', 108, NULL, '2026-08-04 13:36:38.090132+00', false),
	(3667, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'spades', 3, 'joker_indicator', NULL, 0, '2026-08-04 13:36:38.090132+00', false),
	(3668, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'spades', 4, 'discard_pile', NULL, 0, '2026-08-04 13:36:38.090132+00', false),
	(4455, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'clubs', 10, 'draw_pile', NULL, 87, '2026-08-11 10:57:16.546998+00', false),
	(4456, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'spades', 11, 'draw_pile', NULL, 88, '2026-08-11 10:57:16.546998+00', false),
	(4457, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'spades', 2, 'draw_pile', NULL, 89, '2026-08-11 10:57:16.546998+00', false),
	(4189, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'clubs', 12, 'draw_pile', NULL, 29, '2026-08-05 13:27:23.385697+00', false),
	(4190, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'diamonds', 8, 'draw_pile', NULL, 30, '2026-08-05 13:27:23.385697+00', false),
	(4191, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'clubs', 2, 'draw_pile', NULL, 31, '2026-08-05 13:27:23.385697+00', false),
	(4192, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'diamonds', 4, 'draw_pile', NULL, 32, '2026-08-05 13:27:23.385697+00', false),
	(4193, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'clubs', 3, 'draw_pile', NULL, 33, '2026-08-05 13:27:23.385697+00', false),
	(4194, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'spades', 8, 'draw_pile', NULL, 34, '2026-08-05 13:27:23.385697+00', false),
	(4195, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'spades', 6, 'draw_pile', NULL, 35, '2026-08-05 13:27:23.385697+00', false),
	(3651, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'clubs', 2, 'player_hand', 107, 0, '2026-08-04 13:36:38.090132+00', false),
	(3659, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'spades', 3, 'player_hand', 107, 0, '2026-08-04 13:36:38.090132+00', false),
	(3647, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'hearts', 5, 'player_hand', 107, 0, '2026-08-04 13:36:38.090132+00', false),
	(3649, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'spades', 5, 'player_hand', 107, 0, '2026-08-04 13:36:38.090132+00', false),
	(3661, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'clubs', 5, 'player_hand', 107, 0, '2026-08-04 13:36:38.090132+00', false),
	(3655, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'hearts', 6, 'player_hand', 107, 0, '2026-08-04 13:36:38.090132+00', false),
	(3665, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'hearts', 7, 'player_hand', 107, 0, '2026-08-04 13:36:38.090132+00', false),
	(3657, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'hearts', 11, 'player_hand', 107, 0, '2026-08-04 13:36:38.090132+00', false),
	(3653, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'diamonds', 12, 'player_hand', 107, 0, '2026-08-04 13:36:38.090132+00', false),
	(3663, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'hearts', 12, 'player_hand', 107, 0, '2026-08-04 13:36:38.090132+00', false),
	(4196, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'hearts', 10, 'draw_pile', NULL, 36, '2026-08-05 13:27:23.385697+00', false),
	(4197, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'hearts', 6, 'draw_pile', NULL, 37, '2026-08-05 13:27:23.385697+00', false),
	(4198, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'clubs', 1, 'draw_pile', NULL, 38, '2026-08-05 13:27:23.385697+00', false),
	(4199, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'spades', 2, 'draw_pile', NULL, 39, '2026-08-05 13:27:23.385697+00', false),
	(4200, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'diamonds', 10, 'draw_pile', NULL, 40, '2026-08-05 13:27:23.385697+00', false),
	(4201, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'hearts', 5, 'draw_pile', NULL, 41, '2026-08-05 13:27:23.385697+00', false),
	(4202, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'spades', 11, 'draw_pile', NULL, 42, '2026-08-05 13:27:23.385697+00', false),
	(3775, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'diamonds', 2, 'draw_pile', NULL, 31, '2026-08-04 13:57:08.523749+00', false),
	(3776, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'hearts', 9, 'draw_pile', NULL, 32, '2026-08-04 13:57:08.523749+00', false),
	(3777, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'hearts', 9, 'draw_pile', NULL, 33, '2026-08-04 13:57:08.523749+00', false),
	(3778, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'clubs', 5, 'draw_pile', NULL, 34, '2026-08-04 13:57:08.523749+00', false),
	(3779, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'clubs', 6, 'draw_pile', NULL, 35, '2026-08-04 13:57:08.523749+00', false),
	(3780, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'spades', 6, 'draw_pile', NULL, 36, '2026-08-04 13:57:08.523749+00', false),
	(3773, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'diamonds', 6, 'player_hand', 109, NULL, '2026-08-04 13:57:08.523749+00', false),
	(3774, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'diamonds', 1, 'player_hand', 110, 0, '2026-08-04 13:57:08.523749+00', false),
	(4203, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'clubs', 5, 'draw_pile', NULL, 43, '2026-08-05 13:27:23.385697+00', false),
	(4204, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'clubs', 8, 'draw_pile', NULL, 44, '2026-08-05 13:27:23.385697+00', false),
	(4205, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'hearts', 9, 'draw_pile', NULL, 45, '2026-08-05 13:27:23.385697+00', false),
	(4206, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'diamonds', 10, 'draw_pile', NULL, 46, '2026-08-05 13:27:23.385697+00', false),
	(4207, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'spades', 11, 'draw_pile', NULL, 47, '2026-08-05 13:27:23.385697+00', false),
	(4208, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'hearts', 7, 'draw_pile', NULL, 48, '2026-08-05 13:27:23.385697+00', false),
	(4209, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'spades', 4, 'draw_pile', NULL, 49, '2026-08-05 13:27:23.385697+00', false),
	(4210, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'clubs', 5, 'draw_pile', NULL, 50, '2026-08-05 13:27:23.385697+00', false),
	(4211, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'hearts', 5, 'draw_pile', NULL, 51, '2026-08-05 13:27:23.385697+00', false),
	(4212, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'spades', 2, 'draw_pile', NULL, 52, '2026-08-05 13:27:23.385697+00', false),
	(4213, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'spades', 7, 'draw_pile', NULL, 53, '2026-08-05 13:27:23.385697+00', false),
	(4214, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'hearts', 12, 'draw_pile', NULL, 54, '2026-08-05 13:27:23.385697+00', false),
	(4215, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'spades', 9, 'draw_pile', NULL, 55, '2026-08-05 13:27:23.385697+00', false),
	(4216, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'hearts', 4, 'draw_pile', NULL, 56, '2026-08-05 13:27:23.385697+00', false),
	(3641, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'hearts', 6, 'player_hand', 107, 0, '2026-08-04 13:36:38.090132+00', false),
	(3643, '2682653d-a341-4949-a76e-3c135d82b1d2', 2, 'spades', 11, 'player_hand', 107, 0, '2026-08-04 13:36:38.090132+00', false),
	(3645, '2682653d-a341-4949-a76e-3c135d82b1d2', 1, 'spades', 12, 'player_hand', 107, 0, '2026-08-04 13:36:38.090132+00', false),
	(3781, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'hearts', 12, 'draw_pile', NULL, 37, '2026-08-04 13:57:08.523749+00', false),
	(3782, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'diamonds', 13, 'draw_pile', NULL, 38, '2026-08-04 13:57:08.523749+00', false),
	(3783, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'clubs', 3, 'draw_pile', NULL, 39, '2026-08-04 13:57:08.523749+00', false),
	(3784, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'diamonds', 8, 'draw_pile', NULL, 40, '2026-08-04 13:57:08.523749+00', false),
	(3785, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'spades', 2, 'draw_pile', NULL, 41, '2026-08-04 13:57:08.523749+00', false),
	(3786, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'clubs', 1, 'draw_pile', NULL, 42, '2026-08-04 13:57:08.523749+00', false),
	(3787, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'clubs', 7, 'draw_pile', NULL, 43, '2026-08-04 13:57:08.523749+00', false),
	(4217, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'diamonds', 9, 'draw_pile', NULL, 57, '2026-08-05 13:27:23.385697+00', false),
	(4218, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'spades', 9, 'draw_pile', NULL, 58, '2026-08-05 13:27:23.385697+00', false),
	(4219, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'hearts', 13, 'draw_pile', NULL, 59, '2026-08-05 13:27:23.385697+00', false),
	(4220, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'hearts', 6, 'draw_pile', NULL, 60, '2026-08-05 13:27:23.385697+00', false),
	(4221, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'spades', 5, 'draw_pile', NULL, 61, '2026-08-05 13:27:23.385697+00', false),
	(4222, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'spades', 12, 'draw_pile', NULL, 62, '2026-08-05 13:27:23.385697+00', false),
	(4223, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'diamonds', 9, 'draw_pile', NULL, 63, '2026-08-05 13:27:23.385697+00', false),
	(4224, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'diamonds', 6, 'draw_pile', NULL, 64, '2026-08-05 13:27:23.385697+00', false),
	(4225, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'clubs', 11, 'draw_pile', NULL, 65, '2026-08-05 13:27:23.385697+00', false),
	(4226, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'diamonds', 5, 'draw_pile', NULL, 66, '2026-08-05 13:27:23.385697+00', false),
	(4227, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'spades', 10, 'draw_pile', NULL, 67, '2026-08-05 13:27:23.385697+00', false),
	(4228, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'hearts', 7, 'draw_pile', NULL, 68, '2026-08-05 13:27:23.385697+00', false),
	(4229, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'clubs', 9, 'draw_pile', NULL, 69, '2026-08-05 13:27:23.385697+00', false),
	(4230, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'hearts', 12, 'draw_pile', NULL, 70, '2026-08-05 13:27:23.385697+00', false),
	(4231, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'diamonds', 1, 'draw_pile', NULL, 71, '2026-08-05 13:27:23.385697+00', false),
	(4232, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'spades', 13, 'draw_pile', NULL, 72, '2026-08-05 13:27:23.385697+00', false),
	(4233, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'clubs', 7, 'draw_pile', NULL, 73, '2026-08-05 13:27:23.385697+00', false),
	(4234, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'diamonds', 5, 'draw_pile', NULL, 74, '2026-08-05 13:27:23.385697+00', false),
	(4235, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'clubs', 4, 'draw_pile', NULL, 75, '2026-08-05 13:27:23.385697+00', false),
	(4236, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'hearts', 9, 'draw_pile', NULL, 76, '2026-08-05 13:27:23.385697+00', false),
	(4237, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'diamonds', 2, 'draw_pile', NULL, 77, '2026-08-05 13:27:23.385697+00', false),
	(4238, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'spades', 5, 'draw_pile', NULL, 78, '2026-08-05 13:27:23.385697+00', false),
	(4239, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'clubs', 3, 'draw_pile', NULL, 79, '2026-08-05 13:27:23.385697+00', false),
	(4240, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'clubs', 7, 'draw_pile', NULL, 80, '2026-08-05 13:27:23.385697+00', false),
	(4241, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'clubs', 6, 'draw_pile', NULL, 81, '2026-08-05 13:27:23.385697+00', false),
	(4242, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'clubs', 13, 'draw_pile', NULL, 82, '2026-08-05 13:27:23.385697+00', false),
	(4243, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'diamonds', 8, 'draw_pile', NULL, 83, '2026-08-05 13:27:23.385697+00', false),
	(4244, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'hearts', 8, 'draw_pile', NULL, 84, '2026-08-05 13:27:23.385697+00', false),
	(4245, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'diamonds', 4, 'draw_pile', NULL, 85, '2026-08-05 13:27:23.385697+00', false),
	(4246, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'diamonds', 6, 'draw_pile', NULL, 86, '2026-08-05 13:27:23.385697+00', false),
	(4247, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'diamonds', 7, 'draw_pile', NULL, 87, '2026-08-05 13:27:23.385697+00', false),
	(4248, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'clubs', 8, 'draw_pile', NULL, 88, '2026-08-05 13:27:23.385697+00', false),
	(4249, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'diamonds', 3, 'draw_pile', NULL, 89, '2026-08-05 13:27:23.385697+00', false),
	(4250, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'diamonds', 3, 'draw_pile', NULL, 90, '2026-08-05 13:27:23.385697+00', false),
	(4251, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'spades', 1, 'draw_pile', NULL, 91, '2026-08-05 13:27:23.385697+00', false),
	(4252, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'spades', 10, 'draw_pile', NULL, 92, '2026-08-05 13:27:23.385697+00', false),
	(4253, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'spades', 12, 'draw_pile', NULL, 93, '2026-08-05 13:27:23.385697+00', false),
	(4254, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'spades', 3, 'draw_pile', NULL, 94, '2026-08-05 13:27:23.385697+00', false),
	(4255, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'clubs', 13, 'draw_pile', NULL, 95, '2026-08-05 13:27:23.385697+00', false),
	(4256, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'hearts', 1, 'draw_pile', NULL, 96, '2026-08-05 13:27:23.385697+00', false),
	(4257, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'clubs', 6, 'draw_pile', NULL, 97, '2026-08-05 13:27:23.385697+00', false),
	(4258, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'hearts', 11, 'draw_pile', NULL, 98, '2026-08-05 13:27:23.385697+00', false),
	(4259, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'hearts', 2, 'draw_pile', NULL, 99, '2026-08-05 13:27:23.385697+00', false),
	(4260, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'hearts', 13, 'draw_pile', NULL, 100, '2026-08-05 13:27:23.385697+00', false),
	(4261, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'hearts', 3, 'draw_pile', NULL, 101, '2026-08-05 13:27:23.385697+00', false),
	(4262, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'hearts', 4, 'draw_pile', NULL, 102, '2026-08-05 13:27:23.385697+00', false),
	(4263, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'spades', 3, 'draw_pile', NULL, 103, '2026-08-05 13:27:23.385697+00', false),
	(4264, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'hearts', 3, 'draw_pile', NULL, 104, '2026-08-05 13:27:23.385697+00', false),
	(4161, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'hearts', 1, 'player_hand', 117, 0, '2026-08-05 13:27:23.385697+00', false),
	(4162, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'hearts', 8, 'player_hand', 118, 0, '2026-08-05 13:27:23.385697+00', false),
	(4163, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'clubs', 12, 'player_hand', 117, 1, '2026-08-05 13:27:23.385697+00', false),
	(4164, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'spades', 13, 'player_hand', 118, 1, '2026-08-05 13:27:23.385697+00', false),
	(4165, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'diamonds', 2, 'player_hand', 117, 2, '2026-08-05 13:27:23.385697+00', false),
	(4166, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'diamonds', 12, 'player_hand', 118, 2, '2026-08-05 13:27:23.385697+00', false),
	(4167, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'diamonds', 11, 'player_hand', 117, 3, '2026-08-05 13:27:23.385697+00', false),
	(4168, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'spades', 7, 'player_hand', 118, 3, '2026-08-05 13:27:23.385697+00', false),
	(4169, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'spades', 1, 'player_hand', 117, 4, '2026-08-05 13:27:23.385697+00', false),
	(4170, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'hearts', 2, 'player_hand', 118, 4, '2026-08-05 13:27:23.385697+00', false),
	(4171, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'clubs', 10, 'player_hand', 117, 5, '2026-08-05 13:27:23.385697+00', false),
	(4172, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'diamonds', 7, 'player_hand', 118, 5, '2026-08-05 13:27:23.385697+00', false),
	(4173, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'hearts', 11, 'player_hand', 117, 6, '2026-08-05 13:27:23.385697+00', false),
	(4174, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'spades', 6, 'player_hand', 118, 6, '2026-08-05 13:27:23.385697+00', false),
	(4175, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'clubs', 2, 'player_hand', 117, 7, '2026-08-05 13:27:23.385697+00', false),
	(4176, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'hearts', 10, 'player_hand', 118, 7, '2026-08-05 13:27:23.385697+00', false),
	(4177, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'diamonds', 13, 'player_hand', 117, 8, '2026-08-05 13:27:23.385697+00', false),
	(4178, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'diamonds', 13, 'player_hand', 118, 8, '2026-08-05 13:27:23.385697+00', false),
	(4179, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'clubs', 4, 'player_hand', 117, 9, '2026-08-05 13:27:23.385697+00', false),
	(4180, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'diamonds', 11, 'player_hand', 118, 9, '2026-08-05 13:27:23.385697+00', false),
	(4181, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'clubs', 10, 'player_hand', 117, 10, '2026-08-05 13:27:23.385697+00', false),
	(4182, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'spades', 4, 'player_hand', 118, 10, '2026-08-05 13:27:23.385697+00', false),
	(4183, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'clubs', 11, 'player_hand', 117, 11, '2026-08-05 13:27:23.385697+00', false),
	(4184, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'clubs', 1, 'player_hand', 118, 11, '2026-08-05 13:27:23.385697+00', false),
	(4185, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'diamonds', 1, 'player_hand', 117, 12, '2026-08-05 13:27:23.385697+00', false),
	(4186, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'spades', 8, 'player_hand', 118, 12, '2026-08-05 13:27:23.385697+00', false),
	(4187, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 2, 'clubs', 9, 'joker_indicator', NULL, 0, '2026-08-05 13:27:23.385697+00', false),
	(4188, '5fdc877d-12f9-46e4-a09a-e20907e8b14f', 1, 'diamonds', 12, 'discard_pile', NULL, 0, '2026-08-05 13:27:23.385697+00', false),
	(4458, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'clubs', 13, 'draw_pile', NULL, 90, '2026-08-11 10:57:16.546998+00', false),
	(4459, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'hearts', 7, 'draw_pile', NULL, 91, '2026-08-11 10:57:16.546998+00', false),
	(4460, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'hearts', 3, 'draw_pile', NULL, 92, '2026-08-11 10:57:16.546998+00', false),
	(4461, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'diamonds', 10, 'draw_pile', NULL, 93, '2026-08-11 10:57:16.546998+00', false),
	(4462, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'diamonds', 5, 'draw_pile', NULL, 94, '2026-08-11 10:57:16.546998+00', false),
	(4463, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'clubs', 12, 'draw_pile', NULL, 95, '2026-08-11 10:57:16.546998+00', false),
	(4464, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'spades', 11, 'draw_pile', NULL, 96, '2026-08-11 10:57:16.546998+00', false),
	(4465, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'diamonds', 8, 'draw_pile', NULL, 97, '2026-08-11 10:57:16.546998+00', false),
	(4466, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'clubs', 3, 'draw_pile', NULL, 98, '2026-08-11 10:57:16.546998+00', false),
	(4467, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'hearts', 5, 'draw_pile', NULL, 99, '2026-08-11 10:57:16.546998+00', false),
	(4468, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'clubs', 8, 'draw_pile', NULL, 100, '2026-08-11 10:57:16.546998+00', false),
	(4469, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'clubs', 9, 'draw_pile', NULL, 101, '2026-08-11 10:57:16.546998+00', false),
	(4470, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'spades', 5, 'draw_pile', NULL, 102, '2026-08-11 10:57:16.546998+00', false),
	(4471, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'diamonds', 9, 'draw_pile', NULL, 103, '2026-08-11 10:57:16.546998+00', false),
	(4472, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'hearts', 12, 'draw_pile', NULL, 104, '2026-08-11 10:57:16.546998+00', false),
	(4370, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'clubs', 10, 'player_hand', 125, 0, '2026-08-11 10:57:16.546998+00', false),
	(4372, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'spades', 3, 'player_hand', 125, 1, '2026-08-11 10:57:16.546998+00', false),
	(4490, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'clubs', 4, 'discard_pile', NULL, 3, '2026-08-12 12:06:14.623015+00', false),
	(4374, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'hearts', 1, 'player_hand', 125, 2, '2026-08-11 10:57:16.546998+00', false),
	(4376, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'diamonds', 8, 'player_hand', 125, 3, '2026-08-11 10:57:16.546998+00', false),
	(4378, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'spades', 8, 'player_hand', 125, 4, '2026-08-11 10:57:16.546998+00', false),
	(4380, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'diamonds', 7, 'player_hand', 125, 5, '2026-08-11 10:57:16.546998+00', false),
	(4382, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'clubs', 4, 'player_hand', 125, 6, '2026-08-11 10:57:16.546998+00', false),
	(4492, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'clubs', 10, 'discard_pile', NULL, 5, '2026-08-12 12:06:14.623015+00', false),
	(4384, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'hearts', 11, 'player_hand', 125, 7, '2026-08-11 10:57:16.546998+00', false),
	(4386, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'diamonds', 11, 'player_hand', 125, 8, '2026-08-11 10:57:16.546998+00', false),
	(4388, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'spades', 1, 'player_hand', 125, 9, '2026-08-11 10:57:16.546998+00', false),
	(4390, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'clubs', 13, 'player_hand', 125, 10, '2026-08-11 10:57:16.546998+00', false),
	(4392, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'spades', 9, 'player_hand', 125, 11, '2026-08-11 10:57:16.546998+00', false),
	(4493, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'diamonds', 6, 'discard_pile', NULL, 6, '2026-08-12 12:06:14.623015+00', false),
	(4394, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'hearts', 9, 'player_hand', 125, 12, '2026-08-11 10:57:16.546998+00', false),
	(4395, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'clubs', 11, 'joker_indicator', NULL, 0, '2026-08-11 10:57:16.546998+00', false),
	(4396, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'spades', 12, 'discard_pile', NULL, 0, '2026-08-11 10:57:16.546998+00', false),
	(4393, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'clubs', 1, 'player_hand', 124, 0, '2026-08-11 10:57:16.546998+00', false),
	(4377, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'diamonds', 3, 'player_hand', 124, 1, '2026-08-11 10:57:16.546998+00', false),
	(4489, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'clubs', 5, 'discard_pile', NULL, 14, '2026-08-12 12:06:14.623015+00', false),
	(4495, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'clubs', 1, 'player_hand', 127, 0, '2026-08-12 12:06:14.623015+00', false),
	(4486, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'spades', 4, 'player_hand', 128, 0, '2026-08-12 12:06:14.623015+00', false),
	(4496, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'clubs', 4, 'player_hand', 128, 1, '2026-08-12 12:06:14.623015+00', false),
	(4488, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'hearts', 9, 'player_hand', 128, 6, '2026-08-12 12:06:14.623015+00', false),
	(4494, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'hearts', 13, 'player_hand', 128, 11, '2026-08-12 12:06:14.623015+00', false),
	(4487, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'spades', 2, 'player_hand', 127, 3, '2026-08-12 12:06:14.623015+00', false),
	(4491, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'hearts', 12, 'discard_pile', NULL, 1, '2026-08-12 12:06:14.623015+00', false),
	(3788, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'clubs', 8, 'draw_pile', NULL, 44, '2026-08-04 13:57:08.523749+00', false),
	(3789, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'diamonds', 9, 'draw_pile', NULL, 45, '2026-08-04 13:57:08.523749+00', false),
	(3790, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'spades', 12, 'draw_pile', NULL, 46, '2026-08-04 13:57:08.523749+00', false),
	(3791, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'hearts', 12, 'draw_pile', NULL, 47, '2026-08-04 13:57:08.523749+00', false),
	(3792, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'diamonds', 7, 'draw_pile', NULL, 48, '2026-08-04 13:57:08.523749+00', false),
	(3793, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'clubs', 10, 'draw_pile', NULL, 49, '2026-08-04 13:57:08.523749+00', false),
	(3794, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'spades', 4, 'draw_pile', NULL, 50, '2026-08-04 13:57:08.523749+00', false),
	(3795, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'hearts', 11, 'draw_pile', NULL, 51, '2026-08-04 13:57:08.523749+00', false),
	(3796, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'hearts', 8, 'draw_pile', NULL, 52, '2026-08-04 13:57:08.523749+00', false),
	(3797, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'diamonds', 8, 'draw_pile', NULL, 53, '2026-08-04 13:57:08.523749+00', false),
	(3798, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'spades', 5, 'draw_pile', NULL, 54, '2026-08-04 13:57:08.523749+00', false),
	(3799, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'spades', 7, 'draw_pile', NULL, 55, '2026-08-04 13:57:08.523749+00', false),
	(3800, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'hearts', 6, 'draw_pile', NULL, 56, '2026-08-04 13:57:08.523749+00', false),
	(3801, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'spades', 8, 'draw_pile', NULL, 57, '2026-08-04 13:57:08.523749+00', false),
	(3802, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'clubs', 9, 'draw_pile', NULL, 58, '2026-08-04 13:57:08.523749+00', false),
	(3803, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'diamonds', 7, 'draw_pile', NULL, 59, '2026-08-04 13:57:08.523749+00', false),
	(3804, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'spades', 13, 'draw_pile', NULL, 60, '2026-08-04 13:57:08.523749+00', false),
	(3805, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'spades', 13, 'draw_pile', NULL, 61, '2026-08-04 13:57:08.523749+00', false),
	(3806, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'clubs', 9, 'draw_pile', NULL, 62, '2026-08-04 13:57:08.523749+00', false),
	(3807, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'hearts', 1, 'draw_pile', NULL, 63, '2026-08-04 13:57:08.523749+00', false),
	(3808, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'hearts', 8, 'draw_pile', NULL, 64, '2026-08-04 13:57:08.523749+00', false),
	(3809, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'clubs', 11, 'draw_pile', NULL, 65, '2026-08-04 13:57:08.523749+00', false),
	(3810, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'clubs', 3, 'draw_pile', NULL, 66, '2026-08-04 13:57:08.523749+00', false),
	(3811, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'clubs', 7, 'draw_pile', NULL, 67, '2026-08-04 13:57:08.523749+00', false),
	(3812, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'hearts', 6, 'draw_pile', NULL, 68, '2026-08-04 13:57:08.523749+00', false),
	(3813, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'hearts', 7, 'draw_pile', NULL, 69, '2026-08-04 13:57:08.523749+00', false),
	(3814, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'diamonds', 4, 'draw_pile', NULL, 70, '2026-08-04 13:57:08.523749+00', false),
	(3815, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'clubs', 1, 'draw_pile', NULL, 71, '2026-08-04 13:57:08.523749+00', false),
	(3816, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'spades', 10, 'draw_pile', NULL, 72, '2026-08-04 13:57:08.523749+00', false),
	(3817, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'diamonds', 4, 'draw_pile', NULL, 73, '2026-08-04 13:57:08.523749+00', false),
	(3818, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'clubs', 2, 'draw_pile', NULL, 74, '2026-08-04 13:57:08.523749+00', false),
	(3819, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'spades', 12, 'draw_pile', NULL, 75, '2026-08-04 13:57:08.523749+00', false),
	(3820, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'clubs', 10, 'draw_pile', NULL, 76, '2026-08-04 13:57:08.523749+00', false),
	(3821, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'spades', 4, 'draw_pile', NULL, 77, '2026-08-04 13:57:08.523749+00', false),
	(3822, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'clubs', 4, 'draw_pile', NULL, 78, '2026-08-04 13:57:08.523749+00', false),
	(3823, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'clubs', 6, 'draw_pile', NULL, 79, '2026-08-04 13:57:08.523749+00', false),
	(3824, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'hearts', 5, 'draw_pile', NULL, 80, '2026-08-04 13:57:08.523749+00', false),
	(3825, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'hearts', 5, 'draw_pile', NULL, 81, '2026-08-04 13:57:08.523749+00', false),
	(3826, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'spades', 3, 'draw_pile', NULL, 82, '2026-08-04 13:57:08.523749+00', false),
	(3827, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'diamonds', 9, 'draw_pile', NULL, 83, '2026-08-04 13:57:08.523749+00', false),
	(3828, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'hearts', 2, 'draw_pile', NULL, 84, '2026-08-04 13:57:08.523749+00', false),
	(3829, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'diamonds', 10, 'draw_pile', NULL, 85, '2026-08-04 13:57:08.523749+00', false),
	(3830, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'hearts', 4, 'draw_pile', NULL, 86, '2026-08-04 13:57:08.523749+00', false),
	(3831, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'diamonds', 12, 'draw_pile', NULL, 87, '2026-08-04 13:57:08.523749+00', false),
	(3832, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'hearts', 13, 'draw_pile', NULL, 88, '2026-08-04 13:57:08.523749+00', false),
	(3833, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'spades', 7, 'draw_pile', NULL, 89, '2026-08-04 13:57:08.523749+00', false),
	(3834, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'clubs', 12, 'draw_pile', NULL, 90, '2026-08-04 13:57:08.523749+00', false),
	(3835, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'diamonds', 10, 'draw_pile', NULL, 91, '2026-08-04 13:57:08.523749+00', false),
	(3836, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'hearts', 13, 'draw_pile', NULL, 92, '2026-08-04 13:57:08.523749+00', false),
	(3837, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'hearts', 3, 'draw_pile', NULL, 93, '2026-08-04 13:57:08.523749+00', false),
	(3838, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'diamonds', 11, 'draw_pile', NULL, 94, '2026-08-04 13:57:08.523749+00', false),
	(3839, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'diamonds', 3, 'draw_pile', NULL, 95, '2026-08-04 13:57:08.523749+00', false),
	(3840, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'clubs', 4, 'draw_pile', NULL, 96, '2026-08-04 13:57:08.523749+00', false),
	(3841, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'clubs', 12, 'draw_pile', NULL, 97, '2026-08-04 13:57:08.523749+00', false),
	(3842, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'clubs', 13, 'draw_pile', NULL, 98, '2026-08-04 13:57:08.523749+00', false),
	(3843, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'spades', 5, 'draw_pile', NULL, 99, '2026-08-04 13:57:08.523749+00', false),
	(3844, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'spades', 10, 'draw_pile', NULL, 100, '2026-08-04 13:57:08.523749+00', false),
	(3845, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'diamonds', 2, 'draw_pile', NULL, 101, '2026-08-04 13:57:08.523749+00', false),
	(3846, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'hearts', 3, 'draw_pile', NULL, 102, '2026-08-04 13:57:08.523749+00', false),
	(3847, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'spades', 1, 'draw_pile', NULL, 103, '2026-08-04 13:57:08.523749+00', false),
	(3848, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'spades', 1, 'draw_pile', NULL, 104, '2026-08-04 13:57:08.523749+00', false),
	(3745, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'hearts', 2, 'player_hand', 109, 0, '2026-08-04 13:57:08.523749+00', false),
	(3747, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'hearts', 10, 'player_hand', 109, 1, '2026-08-04 13:57:08.523749+00', false),
	(3749, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'diamonds', 12, 'player_hand', 109, 2, '2026-08-04 13:57:08.523749+00', false),
	(3751, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'hearts', 11, 'player_hand', 109, 3, '2026-08-04 13:57:08.523749+00', false),
	(3755, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'spades', 11, 'player_hand', 109, 5, '2026-08-04 13:57:08.523749+00', false),
	(3757, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'spades', 2, 'player_hand', 109, 6, '2026-08-04 13:57:08.523749+00', false),
	(3759, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'diamonds', 13, 'player_hand', 109, 7, '2026-08-04 13:57:08.523749+00', false),
	(3761, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'diamonds', 3, 'player_hand', 109, 8, '2026-08-04 13:57:08.523749+00', false),
	(3763, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'clubs', 13, 'player_hand', 109, 9, '2026-08-04 13:57:08.523749+00', false),
	(3765, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'hearts', 4, 'player_hand', 109, 10, '2026-08-04 13:57:08.523749+00', false),
	(3767, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'diamonds', 1, 'player_hand', 109, 11, '2026-08-04 13:57:08.523749+00', false),
	(3769, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'clubs', 8, 'player_hand', 109, 12, '2026-08-04 13:57:08.523749+00', false),
	(3771, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'spades', 11, 'joker_indicator', NULL, 0, '2026-08-04 13:57:08.523749+00', false),
	(3772, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'spades', 9, 'discard_pile', NULL, 0, '2026-08-04 13:57:08.523749+00', false),
	(3753, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'spades', 9, 'discard_pile', NULL, 1, '2026-08-04 13:57:08.523749+00', false),
	(3758, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'hearts', 1, 'player_hand', 110, 1, '2026-08-04 13:57:08.523749+00', false),
	(3756, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'clubs', 2, 'player_hand', 110, 2, '2026-08-04 13:57:08.523749+00', false),
	(3764, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'spades', 3, 'player_hand', 110, 3, '2026-08-04 13:57:08.523749+00', false),
	(3752, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'diamonds', 5, 'player_hand', 110, 4, '2026-08-04 13:57:08.523749+00', false),
	(3768, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'diamonds', 5, 'player_hand', 110, 5, '2026-08-04 13:57:08.523749+00', false),
	(3770, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'clubs', 5, 'player_hand', 110, 6, '2026-08-04 13:57:08.523749+00', false),
	(3746, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'spades', 6, 'player_hand', 110, 7, '2026-08-04 13:57:08.523749+00', false),
	(3762, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'diamonds', 6, 'player_hand', 110, 8, '2026-08-04 13:57:08.523749+00', false),
	(3766, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'hearts', 7, 'player_hand', 110, 9, '2026-08-04 13:57:08.523749+00', false),
	(3748, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 1, 'spades', 8, 'player_hand', 110, 10, '2026-08-04 13:57:08.523749+00', false),
	(3760, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'hearts', 10, 'player_hand', 110, 11, '2026-08-04 13:57:08.523749+00', false),
	(3750, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'diamonds', 11, 'player_hand', 110, 12, '2026-08-04 13:57:08.523749+00', false),
	(3754, 'd472e1f4-0125-497f-a71e-03bdcf7c65f8', 2, 'clubs', 11, 'player_hand', 110, 13, '2026-08-04 13:57:08.523749+00', false),
	(3850, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'clubs', 8, 'player_hand', 112, 0, '2026-08-05 06:34:37.649338+00', false),
	(3852, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'hearts', 2, 'player_hand', 112, 1, '2026-08-05 06:34:37.649338+00', false),
	(3854, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'spades', 8, 'player_hand', 112, 2, '2026-08-05 06:34:37.649338+00', false),
	(3856, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'clubs', 13, 'player_hand', 112, 3, '2026-08-05 06:34:37.649338+00', false),
	(3858, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'diamonds', 10, 'player_hand', 112, 4, '2026-08-05 06:34:37.649338+00', false),
	(3860, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'spades', 6, 'player_hand', 112, 5, '2026-08-05 06:34:37.649338+00', false),
	(3849, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'spades', 1, 'discard_pile', NULL, 1, '2026-08-05 06:34:37.649338+00', false),
	(3861, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'spades', 5, 'player_hand', 111, 2, '2026-08-05 06:34:37.649338+00', false),
	(3855, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'hearts', 6, 'player_hand', 111, 4, '2026-08-05 06:34:37.649338+00', false),
	(3853, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'clubs', 7, 'player_hand', 111, 5, '2026-08-05 06:34:37.649338+00', false),
	(3857, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'diamonds', 11, 'player_hand', 111, 7, '2026-08-05 06:34:37.649338+00', false),
	(3851, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'clubs', 12, 'player_hand', 111, 9, '2026-08-05 06:34:37.649338+00', false),
	(3859, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'hearts', 12, 'player_hand', 111, 10, '2026-08-05 06:34:37.649338+00', false),
	(3878, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'diamonds', 1, 'draw_pile', NULL, 30, '2026-08-05 06:34:37.649338+00', false),
	(3879, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'hearts', 6, 'draw_pile', NULL, 31, '2026-08-05 06:34:37.649338+00', false),
	(3880, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'diamonds', 6, 'draw_pile', NULL, 32, '2026-08-05 06:34:37.649338+00', false),
	(3881, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'hearts', 7, 'draw_pile', NULL, 33, '2026-08-05 06:34:37.649338+00', false),
	(3882, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'spades', 4, 'draw_pile', NULL, 34, '2026-08-05 06:34:37.649338+00', false),
	(3883, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'clubs', 12, 'draw_pile', NULL, 35, '2026-08-05 06:34:37.649338+00', false),
	(3884, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'clubs', 8, 'draw_pile', NULL, 36, '2026-08-05 06:34:37.649338+00', false),
	(3885, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'clubs', 6, 'draw_pile', NULL, 37, '2026-08-05 06:34:37.649338+00', false),
	(3886, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'clubs', 11, 'draw_pile', NULL, 38, '2026-08-05 06:34:37.649338+00', false),
	(3887, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'diamonds', 5, 'draw_pile', NULL, 39, '2026-08-05 06:34:37.649338+00', false),
	(3888, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'spades', 13, 'draw_pile', NULL, 40, '2026-08-05 06:34:37.649338+00', false),
	(3889, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'clubs', 3, 'draw_pile', NULL, 41, '2026-08-05 06:34:37.649338+00', false),
	(3890, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'hearts', 1, 'draw_pile', NULL, 42, '2026-08-05 06:34:37.649338+00', false),
	(3891, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'hearts', 5, 'draw_pile', NULL, 43, '2026-08-05 06:34:37.649338+00', false),
	(3892, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'hearts', 7, 'draw_pile', NULL, 44, '2026-08-05 06:34:37.649338+00', false),
	(3893, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'hearts', 10, 'draw_pile', NULL, 45, '2026-08-05 06:34:37.649338+00', false),
	(3894, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'diamonds', 4, 'draw_pile', NULL, 46, '2026-08-05 06:34:37.649338+00', false),
	(3895, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'diamonds', 10, 'draw_pile', NULL, 47, '2026-08-05 06:34:37.649338+00', false),
	(3896, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'spades', 13, 'draw_pile', NULL, 48, '2026-08-05 06:34:37.649338+00', false),
	(3897, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'hearts', 8, 'draw_pile', NULL, 49, '2026-08-05 06:34:37.649338+00', false),
	(3898, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'diamonds', 6, 'draw_pile', NULL, 50, '2026-08-05 06:34:37.649338+00', false),
	(3899, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'hearts', 2, 'draw_pile', NULL, 51, '2026-08-05 06:34:37.649338+00', false),
	(3900, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'hearts', 12, 'draw_pile', NULL, 52, '2026-08-05 06:34:37.649338+00', false),
	(3901, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'hearts', 11, 'draw_pile', NULL, 53, '2026-08-05 06:34:37.649338+00', false),
	(3902, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'spades', 7, 'draw_pile', NULL, 54, '2026-08-05 06:34:37.649338+00', false),
	(3903, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'clubs', 7, 'draw_pile', NULL, 55, '2026-08-05 06:34:37.649338+00', false),
	(3904, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'spades', 6, 'draw_pile', NULL, 56, '2026-08-05 06:34:37.649338+00', false),
	(3905, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'spades', 2, 'draw_pile', NULL, 57, '2026-08-05 06:34:37.649338+00', false),
	(3906, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'spades', 9, 'draw_pile', NULL, 58, '2026-08-05 06:34:37.649338+00', false),
	(3907, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'diamonds', 3, 'draw_pile', NULL, 59, '2026-08-05 06:34:37.649338+00', false),
	(3908, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'clubs', 4, 'draw_pile', NULL, 60, '2026-08-05 06:34:37.649338+00', false),
	(3909, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'clubs', 2, 'draw_pile', NULL, 61, '2026-08-05 06:34:37.649338+00', false),
	(3910, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'spades', 3, 'draw_pile', NULL, 62, '2026-08-05 06:34:37.649338+00', false),
	(3911, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'diamonds', 7, 'draw_pile', NULL, 63, '2026-08-05 06:34:37.649338+00', false),
	(3912, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'diamonds', 11, 'draw_pile', NULL, 64, '2026-08-05 06:34:37.649338+00', false),
	(3913, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'clubs', 4, 'draw_pile', NULL, 65, '2026-08-05 06:34:37.649338+00', false),
	(3914, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'diamonds', 2, 'draw_pile', NULL, 66, '2026-08-05 06:34:37.649338+00', false),
	(3915, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'diamonds', 13, 'draw_pile', NULL, 67, '2026-08-05 06:34:37.649338+00', false),
	(3916, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'clubs', 10, 'draw_pile', NULL, 68, '2026-08-05 06:34:37.649338+00', false),
	(3917, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'hearts', 11, 'draw_pile', NULL, 69, '2026-08-05 06:34:37.649338+00', false),
	(3918, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'diamonds', 3, 'draw_pile', NULL, 70, '2026-08-05 06:34:37.649338+00', false),
	(3919, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'clubs', 9, 'draw_pile', NULL, 71, '2026-08-05 06:34:37.649338+00', false),
	(3920, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'hearts', 5, 'draw_pile', NULL, 72, '2026-08-05 06:34:37.649338+00', false),
	(3921, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'hearts', 13, 'draw_pile', NULL, 73, '2026-08-05 06:34:37.649338+00', false),
	(3922, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'diamonds', 9, 'draw_pile', NULL, 74, '2026-08-05 06:34:37.649338+00', false),
	(3923, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'spades', 11, 'draw_pile', NULL, 75, '2026-08-05 06:34:37.649338+00', false),
	(3924, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'diamonds', 8, 'draw_pile', NULL, 76, '2026-08-05 06:34:37.649338+00', false),
	(3925, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'spades', 1, 'draw_pile', NULL, 77, '2026-08-05 06:34:37.649338+00', false),
	(3926, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'spades', 10, 'draw_pile', NULL, 78, '2026-08-05 06:34:37.649338+00', false),
	(3877, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'hearts', 8, 'player_hand', 111, 6, '2026-08-05 06:34:37.649338+00', false),
	(3927, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'hearts', 4, 'draw_pile', NULL, 79, '2026-08-05 06:34:37.649338+00', false),
	(3928, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'spades', 8, 'draw_pile', NULL, 80, '2026-08-05 06:34:37.649338+00', false),
	(3929, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'clubs', 5, 'draw_pile', NULL, 81, '2026-08-05 06:34:37.649338+00', false),
	(3930, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'spades', 9, 'draw_pile', NULL, 82, '2026-08-05 06:34:37.649338+00', false),
	(3931, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'diamonds', 5, 'draw_pile', NULL, 83, '2026-08-05 06:34:37.649338+00', false),
	(3932, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'spades', 11, 'draw_pile', NULL, 84, '2026-08-05 06:34:37.649338+00', false),
	(3933, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'diamonds', 1, 'draw_pile', NULL, 85, '2026-08-05 06:34:37.649338+00', false),
	(3934, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'diamonds', 12, 'draw_pile', NULL, 86, '2026-08-05 06:34:37.649338+00', false),
	(3935, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'hearts', 3, 'draw_pile', NULL, 87, '2026-08-05 06:34:37.649338+00', false),
	(3936, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'hearts', 3, 'draw_pile', NULL, 88, '2026-08-05 06:34:37.649338+00', false),
	(3937, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'clubs', 10, 'draw_pile', NULL, 89, '2026-08-05 06:34:37.649338+00', false),
	(3938, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'clubs', 2, 'draw_pile', NULL, 90, '2026-08-05 06:34:37.649338+00', false),
	(3939, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'diamonds', 13, 'draw_pile', NULL, 91, '2026-08-05 06:34:37.649338+00', false),
	(3940, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'spades', 12, 'draw_pile', NULL, 92, '2026-08-05 06:34:37.649338+00', false),
	(3941, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'diamonds', 12, 'draw_pile', NULL, 93, '2026-08-05 06:34:37.649338+00', false),
	(3942, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'hearts', 10, 'draw_pile', NULL, 94, '2026-08-05 06:34:37.649338+00', false),
	(3943, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'spades', 4, 'draw_pile', NULL, 95, '2026-08-05 06:34:37.649338+00', false),
	(3944, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'clubs', 1, 'draw_pile', NULL, 96, '2026-08-05 06:34:37.649338+00', false),
	(3945, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'diamonds', 2, 'draw_pile', NULL, 97, '2026-08-05 06:34:37.649338+00', false),
	(3946, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'spades', 10, 'draw_pile', NULL, 98, '2026-08-05 06:34:37.649338+00', false),
	(3947, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'diamonds', 7, 'draw_pile', NULL, 99, '2026-08-05 06:34:37.649338+00', false),
	(3948, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'clubs', 6, 'draw_pile', NULL, 100, '2026-08-05 06:34:37.649338+00', false),
	(3949, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'diamonds', 9, 'draw_pile', NULL, 101, '2026-08-05 06:34:37.649338+00', false),
	(3950, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'diamonds', 4, 'draw_pile', NULL, 102, '2026-08-05 06:34:37.649338+00', false),
	(3951, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'hearts', 13, 'draw_pile', NULL, 103, '2026-08-05 06:34:37.649338+00', false),
	(3952, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'spades', 2, 'draw_pile', NULL, 104, '2026-08-05 06:34:37.649338+00', false),
	(3862, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'hearts', 9, 'player_hand', 112, 6, '2026-08-05 06:34:37.649338+00', false),
	(3864, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'diamonds', 8, 'player_hand', 112, 7, '2026-08-05 06:34:37.649338+00', false),
	(4498, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'clubs', 7, 'discard_pile', NULL, 8, '2026-08-12 12:06:14.623015+00', false),
	(3866, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'hearts', 1, 'player_hand', 112, 8, '2026-08-05 06:34:37.649338+00', false),
	(3868, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'spades', 7, 'player_hand', 112, 9, '2026-08-05 06:34:37.649338+00', false),
	(4397, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'spades', 4, 'player_hand', 124, 3, '2026-08-11 10:57:16.546998+00', false),
	(3870, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'spades', 5, 'player_hand', 112, 10, '2026-08-05 06:34:37.649338+00', false),
	(3872, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'hearts', 4, 'player_hand', 112, 11, '2026-08-05 06:34:37.649338+00', false),
	(3874, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'clubs', 9, 'player_hand', 112, 12, '2026-08-05 06:34:37.649338+00', false),
	(3875, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'hearts', 9, 'joker_indicator', NULL, 0, '2026-08-05 06:34:37.649338+00', false),
	(3876, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'clubs', 1, 'discard_pile', NULL, 0, '2026-08-05 06:34:37.649338+00', false),
	(4499, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'hearts', 11, 'joker_indicator', NULL, 0, '2026-08-12 12:06:14.623015+00', false),
	(4500, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'clubs', 8, 'discard_pile', NULL, 0, '2026-08-12 12:06:14.623015+00', false),
	(3865, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'clubs', 3, 'player_hand', 111, 0, '2026-08-05 06:34:37.649338+00', false),
	(3871, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'spades', 3, 'player_hand', 111, 1, '2026-08-05 06:34:37.649338+00', false),
	(3863, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'clubs', 5, 'player_hand', 111, 3, '2026-08-05 06:34:37.649338+00', false),
	(3869, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 2, 'clubs', 11, 'player_hand', 111, 8, '2026-08-05 06:34:37.649338+00', false),
	(3873, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'spades', 12, 'player_hand', 111, 11, '2026-08-05 06:34:37.649338+00', false),
	(3867, '24781a24-d6a5-4c96-9dd6-2248eeb62f7a', 1, 'clubs', 13, 'player_hand', 111, 12, '2026-08-05 06:34:37.649338+00', false),
	(4497, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'spades', 3, 'discard_pile', NULL, 2, '2026-08-12 12:06:14.623015+00', false),
	(4381, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'clubs', 3, 'player_hand', 124, 2, '2026-08-11 10:57:16.546998+00', false),
	(4391, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'clubs', 5, 'player_hand', 124, 4, '2026-08-11 10:57:16.546998+00', false),
	(4369, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'clubs', 6, 'player_hand', 124, 5, '2026-08-11 10:57:16.546998+00', false),
	(4389, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'hearts', 6, 'player_hand', 124, 6, '2026-08-11 10:57:16.546998+00', false),
	(4373, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'hearts', 8, 'player_hand', 124, 7, '2026-08-11 10:57:16.546998+00', false),
	(4375, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'diamonds', 10, 'player_hand', 124, 8, '2026-08-11 10:57:16.546998+00', false),
	(4383, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'clubs', 11, 'player_hand', 124, 9, '2026-08-11 10:57:16.546998+00', false),
	(4479, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'spades', 9, 'player_hand', 127, 13, '2026-08-12 12:06:14.623015+00', false),
	(4371, '1a302635-8655-4125-b88b-ab778b903e87', 1, 'diamonds', 13, 'player_hand', 124, 11, '2026-08-11 10:57:16.546998+00', false),
	(4379, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'diamonds', 13, 'player_hand', 124, 12, '2026-08-11 10:57:16.546998+00', false),
	(4385, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'hearts', 13, 'player_hand', 124, 13, '2026-08-11 10:57:16.546998+00', false),
	(4387, '1a302635-8655-4125-b88b-ab778b903e87', 2, 'clubs', 12, 'discard_pile', NULL, 1, '2026-08-11 10:57:16.546998+00', false),
	(4477, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'hearts', 10, 'discard_pile', NULL, 7, '2026-08-12 12:06:14.623015+00', false),
	(4518, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'spades', 6, 'draw_pile', NULL, 46, '2026-08-12 12:06:14.623015+00', false),
	(4519, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'spades', 10, 'draw_pile', NULL, 47, '2026-08-12 12:06:14.623015+00', false),
	(4520, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'hearts', 7, 'draw_pile', NULL, 48, '2026-08-12 12:06:14.623015+00', false),
	(4521, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'spades', 8, 'draw_pile', NULL, 49, '2026-08-12 12:06:14.623015+00', false),
	(4522, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'spades', 12, 'draw_pile', NULL, 50, '2026-08-12 12:06:14.623015+00', false),
	(4523, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'diamonds', 8, 'draw_pile', NULL, 51, '2026-08-12 12:06:14.623015+00', false),
	(4524, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'clubs', 3, 'draw_pile', NULL, 52, '2026-08-12 12:06:14.623015+00', false),
	(4525, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'diamonds', 3, 'draw_pile', NULL, 53, '2026-08-12 12:06:14.623015+00', false),
	(4526, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'diamonds', 9, 'draw_pile', NULL, 54, '2026-08-12 12:06:14.623015+00', false),
	(4527, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'spades', 7, 'draw_pile', NULL, 55, '2026-08-12 12:06:14.623015+00', false),
	(4503, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'spades', 4, 'player_hand', 128, 2, '2026-08-12 12:06:14.623015+00', false),
	(4476, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'hearts', 4, 'player_hand', 128, 3, '2026-08-12 12:06:14.623015+00', false),
	(4508, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'hearts', 5, 'player_hand', 128, 4, '2026-08-12 12:06:14.623015+00', false),
	(4512, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'spades', 9, 'player_hand', 128, 7, '2026-08-12 12:06:14.623015+00', false),
	(4514, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'hearts', 11, 'player_hand', 128, 9, '2026-08-12 12:06:14.623015+00', false),
	(4507, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'diamonds', 13, 'player_hand', 128, 12, '2026-08-12 12:06:14.623015+00', false),
	(4502, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'clubs', 6, 'discard_pile', NULL, 10, '2026-08-12 12:06:14.623015+00', false),
	(4515, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'diamonds', 7, 'discard_pile', NULL, 15, '2026-08-12 12:06:14.623015+00', false),
	(4511, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'clubs', 7, 'discard_pile', NULL, 11, '2026-08-12 12:06:14.623015+00', false),
	(4510, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'spades', 3, 'discard_pile', NULL, 12, '2026-08-12 12:06:14.623015+00', false),
	(4509, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'diamonds', 12, 'discard_pile', NULL, 13, '2026-08-12 12:06:14.623015+00', false),
	(4513, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'hearts', 6, 'discard_pile', NULL, 16, '2026-08-12 12:06:14.623015+00', false),
	(4504, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'clubs', 1, 'player_hand', 127, 1, '2026-08-12 12:06:14.623015+00', false),
	(4475, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'diamonds', 1, 'player_hand', 127, 2, '2026-08-12 12:06:14.623015+00', false),
	(4501, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'hearts', 2, 'player_hand', 127, 4, '2026-08-12 12:06:14.623015+00', false),
	(4505, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'clubs', 2, 'player_hand', 127, 5, '2026-08-12 12:06:14.623015+00', false),
	(4516, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'diamonds', 2, 'player_hand', 127, 6, '2026-08-12 12:06:14.623015+00', false),
	(4474, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'spades', 2, 'player_hand', 127, 7, '2026-08-12 12:06:14.623015+00', false),
	(4473, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'diamonds', 5, 'player_hand', 127, 8, '2026-08-12 12:06:14.623015+00', false),
	(4506, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'hearts', 9, 'player_hand', 127, 12, '2026-08-12 12:06:14.623015+00', false),
	(4517, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'clubs', 8, 'player_hand', 128, NULL, '2026-08-12 12:06:14.623015+00', false),
	(4528, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'spades', 1, 'draw_pile', NULL, 56, '2026-08-12 12:06:14.623015+00', false),
	(4529, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'diamonds', 7, 'draw_pile', NULL, 57, '2026-08-12 12:06:14.623015+00', false),
	(4530, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'diamonds', 9, 'draw_pile', NULL, 58, '2026-08-12 12:06:14.623015+00', false),
	(4531, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'diamonds', 5, 'draw_pile', NULL, 59, '2026-08-12 12:06:14.623015+00', false),
	(4532, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'spades', 11, 'draw_pile', NULL, 60, '2026-08-12 12:06:14.623015+00', false),
	(4533, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'hearts', 2, 'draw_pile', NULL, 61, '2026-08-12 12:06:14.623015+00', false),
	(4534, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'diamonds', 11, 'draw_pile', NULL, 62, '2026-08-12 12:06:14.623015+00', false),
	(4481, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'hearts', 7, 'discard_pile', NULL, 9, '2026-08-12 12:06:14.623015+00', false),
	(4535, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'hearts', 13, 'draw_pile', NULL, 63, '2026-08-12 12:06:14.623015+00', false),
	(4536, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'clubs', 3, 'draw_pile', NULL, 64, '2026-08-12 12:06:14.623015+00', false),
	(4537, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'hearts', 8, 'draw_pile', NULL, 65, '2026-08-12 12:06:14.623015+00', false),
	(4538, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'spades', 7, 'draw_pile', NULL, 66, '2026-08-12 12:06:14.623015+00', false),
	(4539, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'hearts', 6, 'draw_pile', NULL, 67, '2026-08-12 12:06:14.623015+00', false),
	(4540, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'hearts', 12, 'draw_pile', NULL, 68, '2026-08-12 12:06:14.623015+00', false),
	(4541, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'diamonds', 6, 'draw_pile', NULL, 69, '2026-08-12 12:06:14.623015+00', false),
	(4542, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'spades', 6, 'draw_pile', NULL, 70, '2026-08-12 12:06:14.623015+00', false),
	(4543, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'diamonds', 4, 'draw_pile', NULL, 71, '2026-08-12 12:06:14.623015+00', false),
	(4544, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'spades', 8, 'draw_pile', NULL, 72, '2026-08-12 12:06:14.623015+00', false),
	(4545, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'diamonds', 8, 'draw_pile', NULL, 73, '2026-08-12 12:06:14.623015+00', false),
	(4546, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'diamonds', 2, 'draw_pile', NULL, 74, '2026-08-12 12:06:14.623015+00', false),
	(4547, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'clubs', 6, 'draw_pile', NULL, 75, '2026-08-12 12:06:14.623015+00', false),
	(4548, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'spades', 13, 'draw_pile', NULL, 76, '2026-08-12 12:06:14.623015+00', false),
	(4549, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'hearts', 10, 'draw_pile', NULL, 77, '2026-08-12 12:06:14.623015+00', false),
	(4550, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'spades', 10, 'draw_pile', NULL, 78, '2026-08-12 12:06:14.623015+00', false),
	(4551, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'hearts', 3, 'draw_pile', NULL, 79, '2026-08-12 12:06:14.623015+00', false),
	(4552, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'hearts', 5, 'draw_pile', NULL, 80, '2026-08-12 12:06:14.623015+00', false),
	(4553, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'clubs', 13, 'draw_pile', NULL, 81, '2026-08-12 12:06:14.623015+00', false),
	(4554, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'hearts', 8, 'draw_pile', NULL, 82, '2026-08-12 12:06:14.623015+00', false),
	(4555, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'diamonds', 3, 'draw_pile', NULL, 83, '2026-08-12 12:06:14.623015+00', false),
	(4556, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'clubs', 2, 'draw_pile', NULL, 84, '2026-08-12 12:06:14.623015+00', false),
	(4557, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'clubs', 13, 'draw_pile', NULL, 85, '2026-08-12 12:06:14.623015+00', false),
	(4558, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'spades', 5, 'draw_pile', NULL, 86, '2026-08-12 12:06:14.623015+00', false),
	(4559, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'hearts', 4, 'draw_pile', NULL, 87, '2026-08-12 12:06:14.623015+00', false),
	(4560, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'diamonds', 10, 'draw_pile', NULL, 88, '2026-08-12 12:06:14.623015+00', false),
	(4561, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'clubs', 9, 'draw_pile', NULL, 89, '2026-08-12 12:06:14.623015+00', false),
	(4562, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'spades', 12, 'draw_pile', NULL, 90, '2026-08-12 12:06:14.623015+00', false),
	(4563, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'clubs', 10, 'draw_pile', NULL, 91, '2026-08-12 12:06:14.623015+00', false),
	(4564, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'clubs', 12, 'draw_pile', NULL, 92, '2026-08-12 12:06:14.623015+00', false),
	(4565, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'clubs', 11, 'draw_pile', NULL, 93, '2026-08-12 12:06:14.623015+00', false),
	(4566, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'diamonds', 1, 'draw_pile', NULL, 94, '2026-08-12 12:06:14.623015+00', false),
	(4567, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'clubs', 12, 'draw_pile', NULL, 95, '2026-08-12 12:06:14.623015+00', false),
	(4568, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'spades', 1, 'draw_pile', NULL, 96, '2026-08-12 12:06:14.623015+00', false),
	(4569, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'hearts', 1, 'draw_pile', NULL, 97, '2026-08-12 12:06:14.623015+00', false),
	(4570, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'hearts', 1, 'draw_pile', NULL, 98, '2026-08-12 12:06:14.623015+00', false),
	(4571, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'clubs', 11, 'draw_pile', NULL, 99, '2026-08-12 12:06:14.623015+00', false),
	(4572, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'spades', 11, 'draw_pile', NULL, 100, '2026-08-12 12:06:14.623015+00', false),
	(4573, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'hearts', 3, 'draw_pile', NULL, 101, '2026-08-12 12:06:14.623015+00', false),
	(4574, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'diamonds', 10, 'draw_pile', NULL, 102, '2026-08-12 12:06:14.623015+00', false),
	(4575, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'diamonds', 12, 'draw_pile', NULL, 103, '2026-08-12 12:06:14.623015+00', false),
	(4576, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'spades', 13, 'draw_pile', NULL, 104, '2026-08-12 12:06:14.623015+00', false),
	(4485, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'diamonds', 4, 'discard_pile', NULL, 4, '2026-08-12 12:06:14.623015+00', false),
	(4483, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'spades', 5, 'player_hand', 127, 9, '2026-08-12 12:06:14.623015+00', false),
	(4484, '506f0e0f-5575-4332-b37f-807fc71397d9', 2, 'clubs', 9, 'player_hand', 128, 8, '2026-08-12 12:06:14.623015+00', false),
	(4480, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'diamonds', 11, 'player_hand', 128, 10, '2026-08-12 12:06:14.623015+00', false),
	(4482, '506f0e0f-5575-4332-b37f-807fc71397d9', 1, 'clubs', 5, 'player_hand', 127, 10, '2026-08-12 12:06:14.623015+00', false);


--
-- Data for Name: game_command_receipts; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: game_events; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: payments; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."payments" ("id", "user_id", "client_request_id", "razorpay_order_id", "razorpay_payment_id", "amount", "currency", "status", "razorpay_status", "payment_method", "signature", "error_code", "error_description", "error_reason", "receipt", "metadata", "created_at", "updated_at", "paid_at", "failed_at", "fulfilment_status", "amount_refunded", "refund_status", "refund_requested_at") VALUES
	('5c2c79c7-5eb1-4c89-8098-330d59417642', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', 'e012f720-befa-4719-badd-8ba6dc88bccc', 'order_TO32okJV6nnkpC', 'pay_TO37QibZFRTmZ9', 100, 'INR', 'captured', 'captured', 'paylater', 'd22d0caee604c3446541e2ac6cf32c19a09bba2ef07881f8f33bae15ce3ed01b', NULL, NULL, NULL, 'rcpt_c6c78dc55d744f54b41d1c5ad698fa20', '{"user_id": "d79ddd16-87a4-46d6-bce9-32d786e853e9"}', '2026-08-10 11:19:57.458231+00', '2026-08-10 11:24:40.965809+00', '2026-08-10 11:24:40.515+00', NULL, 'pending', 0, 'none', NULL),
	('60697c07-fb72-463e-bbc2-82c5a674acfc', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', '419cf1ae-9706-462c-a92a-e2805cae9afa', 'order_TO3BZejQkCPn4x', NULL, 100, 'INR', 'created', NULL, NULL, NULL, NULL, NULL, NULL, 'rcpt_f31c0957da714abb8606c64c9261c91b', '{"user_id": "d79ddd16-87a4-46d6-bce9-32d786e853e9"}', '2026-08-10 11:28:15.1246+00', '2026-08-10 11:28:15.1246+00', NULL, NULL, 'pending', 0, 'none', NULL),
	('03a57231-283b-4dc7-8209-73fc0b37abad', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', 'b7deb76b-99a1-4aa5-bee9-f4e71746c97c', 'order_TO3F1EZtDlxizX', 'pay_TO3Fnl0HvXhboa', 100, 'INR', 'captured', 'captured', 'paylater', '398786881868fc196c6ab192d2a89a2e2e44e2f36783717cad580d145a3be960', NULL, NULL, NULL, 'rcpt_44834764b6694fbbb603d46f8efa4811', '{"user_id": "d79ddd16-87a4-46d6-bce9-32d786e853e9"}', '2026-08-10 11:31:30.470934+00', '2026-08-10 11:32:28.737396+00', '2026-08-10 11:32:28.635+00', NULL, 'pending', 0, 'none', NULL),
	('a27bba3f-d1bb-4472-9d64-a658902b231a', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', '5eca3195-2cba-48f6-96bc-287d3f93de07', 'order_TO3kUW0WOjG4M9', NULL, 100, 'INR', 'created', NULL, NULL, NULL, NULL, NULL, NULL, 'rcpt_7d9318a0402f4c1b8d81d87412221bf6', '{"user_id": "d79ddd16-87a4-46d6-bce9-32d786e853e9"}', '2026-08-10 12:01:18.456649+00', '2026-08-10 12:01:18.456649+00', NULL, NULL, 'pending', 0, 'none', NULL),
	('bb0ea8da-1482-4210-8e42-91420c58aa1e', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', '4cc502af-af47-428d-b4d9-cc2b82be9bcb', 'order_TO3ldXpjGjUHlT', 'pay_TO3mLbz6iEFQEh', 100, 'INR', 'captured', 'captured', 'paylater', NULL, NULL, NULL, NULL, 'rcpt_79a0fde323b5470da60d7f9352981ed9', '{"user_id": "d79ddd16-87a4-46d6-bce9-32d786e853e9"}', '2026-08-10 12:02:23.504742+00', '2026-08-10 12:03:08.08524+00', '2026-08-10 12:03:07.984+00', NULL, 'pending', 0, 'none', NULL),
	('52da6414-df68-4d6e-9f51-cb6415dc060d', '43258ae6-597b-4ddd-9e62-8139f40273c9', '52745e4c-e1b5-467f-8368-e30faf4b8d9f', 'order_TOKkmEGslrXCLZ', NULL, 100, 'INR', 'created', NULL, NULL, NULL, NULL, NULL, NULL, 'rcpt_9fce18ff740f47cb948cf4ea1e2f66b0', '{"user_id": "43258ae6-597b-4ddd-9e62-8139f40273c9"}', '2026-08-11 04:39:22.120388+00', '2026-08-11 04:39:22.120388+00', NULL, NULL, 'pending', 0, 'none', NULL),
	('5d3242c1-c4c9-4f0a-9bdb-885d6a82c85b', '43258ae6-597b-4ddd-9e62-8139f40273c9', '5475ad4a-9262-4c3d-a888-53a44f4ecb9b', 'order_TOKnCLtHUsJ3CI', NULL, 100, 'INR', 'created', NULL, NULL, NULL, NULL, NULL, NULL, 'rcpt_a0826567c158454dafda686dbc46d4cc', '{"user_id": "43258ae6-597b-4ddd-9e62-8139f40273c9"}', '2026-08-11 04:41:39.375923+00', '2026-08-11 04:41:39.375923+00', NULL, NULL, 'pending', 0, 'none', NULL),
	('f4cdfc5e-9af2-4372-ad77-78f0423701c2', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', '610d5175-9fe2-4ca4-b152-f55034706461', 'order_TQiOqxYH0FEPq7', NULL, 100, 'INR', 'created', NULL, NULL, NULL, NULL, NULL, NULL, 'rcpt_f158ea82f6e7488faa44e5febba46156', '{"user_id": "d79ddd16-87a4-46d6-bce9-32d786e853e9"}', '2026-08-17 05:05:15.797595+00', '2026-08-17 05:05:15.797595+00', NULL, NULL, 'pending', 0, 'none', NULL),
	('a7a0361d-85f7-4471-b171-f14952a1b5c2', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', '81fd7bc0-d17a-4737-bd3e-67ee7b4ea309', 'order_TfPR0YlxrMuovs', NULL, 199999, 'INR', 'created', NULL, NULL, NULL, NULL, NULL, NULL, 'rcpt_37e54fc55afb4094b19d30b55b7c306c', '{"user_id": "cf37ab71-3dc4-44c3-ab9a-812c049074ad"}', '2026-09-23 08:17:08.832113+00', '2026-09-23 08:17:08.832113+00', NULL, NULL, 'pending', 0, 'none', NULL),
	('8839d472-9bbb-4a0b-925f-2930a84cde59', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', '21f6f258-9526-4ff1-8787-852eb1eba1fd', 'order_TfT8n5CNsE9ViY', 'pay_TfTAWVehGzYuy4', 189999, 'INR', 'captured', 'captured', 'wallet', 'dd15707fa6b089b3064ae3afb35664fe2db224d9a0412fe8784d5ed33b073692', NULL, NULL, NULL, 'rcpt_160ab39ae36f4f78b951e800b3e02b3a', '{"user_id": "cf37ab71-3dc4-44c3-ab9a-812c049074ad"}', '2026-09-23 11:54:40.524896+00', '2026-09-23 11:56:55.949051+00', '2026-09-23 11:56:55.494+00', NULL, 'pending', 0, 'none', NULL),
	('233bb98a-a284-454d-9259-c935745800e7', 'cf37ab71-3dc4-44c3-ab9a-812c049074ad', '5734ff1c-e453-4b2b-a3b4-ae1912f066d0', 'order_TfU79FtfLkwm1r', 'pay_TfU7Un4XkTO2hr', 999, 'INR', 'captured', 'captured', 'wallet', NULL, NULL, NULL, NULL, 'rcpt_106d3b8079824b21836bb1f72c2a250f', '{"user_id": "cf37ab71-3dc4-44c3-ab9a-812c049074ad"}', '2026-09-23 12:51:48.854639+00', '2026-09-23 12:52:20.06733+00', '2026-09-23 12:52:19.652+00', NULL, 'pending', 0, 'none', NULL),
	('52d18443-66a2-408e-9458-2df0a2eec305', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', '2faf83a6-4ade-41e3-a742-f7809880620f', 'order_Tl21RB0ou1vfCh', NULL, 8000, 'INR', 'created', NULL, NULL, NULL, NULL, NULL, NULL, 'rcpt_59cda69f369a4444b8bc5f7b87d4f1cc', '{"coins": 500, "user_id": "5a12a78c-4a6b-489a-88f7-66e579c5e9e5", "package_id": "coins_500"}', '2026-10-07 13:17:00.225979+00', '2026-10-07 13:17:00.225979+00', NULL, NULL, 'pending', 0, 'none', NULL),
	('ff24113f-5c0a-42b8-b344-5efdca6394a7', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', '5dc5cc3f-8554-4878-9963-eee42af94d2b', 'order_Tl2D4SzJlGQAJP', 'pay_Tl2DfCUc3iusAS', 8000, 'INR', 'captured', 'captured', 'wallet', NULL, NULL, NULL, NULL, 'rcpt_46d2b49d0cf745778d5e48c48ecb26a7', '{"coins": 500, "user_id": "5a12a78c-4a6b-489a-88f7-66e579c5e9e5", "package_id": "coins_500"}', '2026-10-07 13:28:00.650754+00', '2026-10-07 13:28:49.054675+00', '2026-10-07 13:28:48.173+00', NULL, 'completed', 0, 'none', NULL);


--
-- Data for Name: payment_attempts; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."payment_attempts" ("id", "payment_id", "attempt_number", "razorpay_payment_id", "status", "error_code", "error_description", "created_at", "updated_at") VALUES
	('674cfd0b-d96c-456f-948d-6ebab4f2d904', '5c2c79c7-5eb1-4c89-8098-330d59417642', 1, 'pay_TO37QibZFRTmZ9', 'captured', NULL, NULL, '2026-08-10 11:24:41.171862+00', '2026-08-10 11:24:41.171862+00'),
	('81204b5e-69a7-485c-96f0-016ac7ef7ccb', '03a57231-283b-4dc7-8209-73fc0b37abad', 1, 'pay_TO3Fnl0HvXhboa', 'captured', NULL, NULL, '2026-08-10 11:32:29.269506+00', '2026-08-10 11:32:29.269506+00'),
	('dc005273-e9ac-4628-816b-ddc2898343b2', '8839d472-9bbb-4a0b-925f-2930a84cde59', 1, 'pay_TfTAWVehGzYuy4', 'captured', NULL, NULL, '2026-09-23 11:56:56.854763+00', '2026-09-23 11:56:56.854763+00');


--
-- Data for Name: payment_refunds; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: profiles; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."profiles" ("id", "display_name", "email", "photo_url", "coins", "level", "created_at", "updated_at", "notification_topic", "games_played", "games_won", "total_score", "total_points", "first_place", "second_place", "third_place", "longest_win_streak", "current_win_streak") VALUES
	('d79ddd16-87a4-46d6-bce9-32d786e853e9', 'test123 123', 'test123457123@gmail.com', 'https://lh3.googleusercontent.com/a/ACg8ocJ0u8SyTr1euftvVKq8T3qNoiFeHCbiVa0k7q1B-a20TO9VHg=s96-c', 0, 1, '2026-07-17 07:38:09.418028+00', '2026-10-12 07:33:14.002177+00', 'd79ddd16-87a4-46d6-bce9-32d786e853e9', 13, 7, 1330, 530, 7, 6, 0, 4, 2),
	('b711de9f-5066-4e0d-b4b4-7ca48d3a17cf', 'housie tambola', 'housietambola1000@gmail.com', 'https://lh3.googleusercontent.com/a/ACg8ocLsBXIxZN7SwkfMYYvR_yzOO7oldmasD8toc4X8oUxbq2N37g=s96-c', 0, 1, '2026-08-13 05:33:53.518305+00', '2026-08-13 05:33:53.518305+00', 'b711de9f-5066-4e0d-b4b4-7ca48d3a17cf', 0, 0, 0, 0, 0, 0, 0, 0, 0),
	('2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', 'housie housie', 'housieconnect@gmail.com', 'https://lh3.googleusercontent.com/a/ACg8ocJxuaVBlC92xJsR5FpPK5hOkeTaUqFinD3OPl4pvu-QCIX_kw=s1337', 0, 1, '2026-07-30 10:48:08.585658+00', '2026-08-06 13:51:24.812021+00', '2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', 2, 1, 190, 80, 1, 1, 0, 1, 0),
	('e1b0785d-1788-4629-97de-19a5faa756f3', 'tester', 'card.game.support@gmail.com', 'https://lh3.googleusercontent.com/a/ACg8ocLT-QEKLqiwqGRAtR8NCLSfa9oSxfv27e_gL6OFoVqdN_DtSQ=s96-c', 0, 1, '2026-08-14 06:52:38.957311+00', '2026-08-14 06:52:38.957311+00', 'e1b0785d-1788-4629-97de-19a5faa756f3', 0, 0, 0, 0, 0, 0, 0, 0, 0),
	('a92cba64-e500-4cf9-a978-c0f3eba59ef3', 'Test 123', 'test4wielabs@gmail.com', 'https://lh3.googleusercontent.com/a/ACg8ocK8kLXeQmVgOaj0fAVc68BwJmzYLiJ06g6bB5yYTlDQ_gANig=s96-c', 0, 1, '2026-08-12 07:03:43.627704+00', '2026-11-16 07:52:48.252872+00', 'a92cba64-e500-4cf9-a978-c0f3eba59ef3', 2, 2, 245, 100, 2, 0, 0, 2, 2),
	('43258ae6-597b-4ddd-9e62-8139f40273c9', 'test 123', 'test4wielabs2@gmail.com', 'https://lh3.googleusercontent.com/a/ACg8ocLnh-TJPMZ6lN13rOIt9EHhepcq88l7OPTvGCiGTz7oBnxDCQ=s96-c', 0, 1, '2026-08-11 04:39:11.439277+00', '2026-11-16 07:59:33.251952+00', '43258ae6-597b-4ddd-9e62-8139f40273c9', 7, 5, 835, 310, 5, 2, 0, 2, 1),
	('5a12a78c-4a6b-489a-88f7-66e579c5e9e5', 'tester review', 'cardgame.review@gmail.com', 'https://lh3.googleusercontent.com/a/ACg8ocLLdo3Ne7oPBUvfq5jTB0VJiQpauNdPyJj0uJpF4youWbS4hA=s1337', 500, 1, '2026-10-05 07:55:36.201083+00', '2026-10-07 13:28:48.733+00', '5a12a78c-4a6b-489a-88f7-66e579c5e9e5', 7, 6, 895, 320, 6, 0, 1, 3, 3);


--
-- Data for Name: razorpay_webhook_events; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."razorpay_webhook_events" ("id", "event_id", "event_type", "payload", "processed", "processing_error", "created_at", "processed_at") VALUES
	('65eec667-bab3-4426-9d66-afe33d03bb57', 'TO3mMXxJCX9kvV', 'payment.authorized', '{"event": "payment.authorized", "entity": "event", "payload": {"payment": {"entity": {"id": "pay_TO3mLbz6iEFQEh", "fee": null, "tax": null, "vpa": null, "bank": null, "email": "test123457123@gmail.com", "notes": {"user_id": "d79ddd16-87a4-46d6-bce9-32d786e853e9", "client_request_id": "4cc502af-af47-428d-b4d9-cc2b82be9bcb"}, "amount": 100, "entity": "payment", "method": "paylater", "reward": null, "status": "authorized", "wallet": "amazonpay", "card_id": null, "contact": "+919701779683", "captured": false, "currency": "INR", "order_id": "order_TO3ldXpjGjUHlT", "created_at": 1786363384, "error_code": null, "error_step": null, "invoice_id": null, "description": "Payment", "error_reason": null, "error_source": null, "acquirer_data": {"transaction_id": null}, "international": false, "refund_status": null, "amount_refunded": 0, "error_description": null}}}, "contains": ["payment"], "account_id": "acc_TNyNzof2KGZsna", "created_at": 1786363384}', true, NULL, '2026-08-10 12:03:07.084802+00', '2026-08-10 12:03:08.129+00'),
	('bdfc2c3f-5958-4e8e-bf53-49144b9868d3', 'TO3mNBpGmjGo2X', 'payment.captured', '{"event": "payment.captured", "entity": "event", "payload": {"payment": {"entity": {"id": "pay_TO3mLbz6iEFQEh", "fee": 2, "tax": 0, "vpa": null, "bank": null, "email": "test123457123@gmail.com", "notes": {"user_id": "d79ddd16-87a4-46d6-bce9-32d786e853e9", "client_request_id": "4cc502af-af47-428d-b4d9-cc2b82be9bcb"}, "amount": 100, "entity": "payment", "method": "paylater", "reward": null, "status": "captured", "wallet": "amazonpay", "card_id": null, "contact": "+919701779683", "captured": true, "currency": "INR", "order_id": "order_TO3ldXpjGjUHlT", "created_at": 1786363384, "error_code": null, "error_step": null, "invoice_id": null, "base_amount": 100, "description": "Payment", "error_reason": null, "error_source": null, "acquirer_data": {"transaction_id": null}, "international": false, "refund_status": null, "amount_refunded": 0, "error_description": null}}}, "contains": ["payment"], "account_id": "acc_TNyNzof2KGZsna", "created_at": 1786363384}', true, NULL, '2026-08-10 12:03:07.393177+00', '2026-08-10 12:03:08.164+00'),
	('3b1f6005-a495-453e-bd5c-c26091a412e5', 'TfTAwXTVHWyurE', 'payment.captured', '{"event": "payment.captured", "entity": "event", "payload": {"payment": {"entity": {"id": "pay_TfTAWVehGzYuy4", "fee": 4484, "tax": 684, "vpa": null, "bank": null, "email": "test@gmail.com", "notes": {"user_id": "cf37ab71-3dc4-44c3-ab9a-812c049074ad", "client_request_id": "21f6f258-9526-4ff1-8787-852eb1eba1fd"}, "amount": 189999, "entity": "payment", "method": "wallet", "reward": null, "status": "captured", "wallet": "mobikwik", "card_id": null, "contact": "+919701779683", "captured": true, "currency": "INR", "order_id": "order_TfT8n5CNsE9ViY", "created_at": 1790164579, "error_code": null, "error_step": null, "invoice_id": null, "base_amount": 189999, "description": "Payment", "error_reason": null, "error_source": null, "acquirer_data": {"transaction_id": null}, "international": false, "refund_status": null, "amount_refunded": 0, "error_description": null}}}, "contains": ["payment"], "account_id": "acc_TNyNzof2KGZsna", "created_at": 1790164602}', true, NULL, '2026-09-23 11:56:43.550982+00', '2026-09-23 11:56:44.717+00'),
	('db7be83b-bf62-41db-b724-1123fd301c2d', 'TfTAvpLT6hScQ2', 'payment.authorized', '{"event": "payment.authorized", "entity": "event", "payload": {"payment": {"entity": {"id": "pay_TfTAWVehGzYuy4", "fee": null, "tax": null, "vpa": null, "bank": null, "email": "test@gmail.com", "notes": {"user_id": "cf37ab71-3dc4-44c3-ab9a-812c049074ad", "client_request_id": "21f6f258-9526-4ff1-8787-852eb1eba1fd"}, "amount": 189999, "entity": "payment", "method": "wallet", "status": "authorized", "wallet": "mobikwik", "card_id": null, "contact": "+919701779683", "captured": false, "currency": "INR", "order_id": "order_TfT8n5CNsE9ViY", "created_at": 1790164579, "error_code": null, "error_step": null, "invoice_id": null, "description": "Payment", "error_reason": null, "error_source": null, "acquirer_data": {"transaction_id": null}, "international": false, "refund_status": null, "amount_refunded": 0, "error_description": null}}}, "contains": ["payment"], "account_id": "acc_TNyNzof2KGZsna", "created_at": 1790164601}', true, NULL, '2026-09-23 11:56:43.883806+00', '2026-09-23 11:56:44.991+00'),
	('5059983b-1dc4-4a10-a228-c28760176fc9', 'TfU7eBfImnZ3rO', 'payment.authorized', '{"event": "payment.authorized", "entity": "event", "payload": {"payment": {"entity": {"id": "pay_TfU7Un4XkTO2hr", "fee": null, "tax": null, "vpa": null, "bank": null, "email": "test@gmail.com", "notes": {"user_id": "cf37ab71-3dc4-44c3-ab9a-812c049074ad", "client_request_id": "5734ff1c-e453-4b2b-a3b4-ae1912f066d0"}, "amount": 999, "entity": "payment", "method": "wallet", "status": "authorized", "wallet": "mobikwik", "card_id": null, "contact": "+919701779683", "captured": false, "currency": "INR", "order_id": "order_TfU79FtfLkwm1r", "created_at": 1790167928, "error_code": null, "error_step": null, "invoice_id": null, "description": "Payment", "error_reason": null, "error_source": null, "acquirer_data": {"transaction_id": null}, "international": false, "refund_status": null, "amount_refunded": 0, "error_description": null}}}, "contains": ["payment"], "account_id": "acc_TNyNzof2KGZsna", "created_at": 1790167936}', true, NULL, '2026-09-23 12:52:19.011599+00', '2026-09-23 12:52:19.867+00'),
	('b666f2b6-9385-4ea3-8f96-b8fc04d59491', 'TfU7ewXwbGw76e', 'payment.captured', '{"event": "payment.captured", "entity": "event", "payload": {"payment": {"entity": {"id": "pay_TfU7Un4XkTO2hr", "fee": 24, "tax": 4, "vpa": null, "bank": null, "email": "test@gmail.com", "notes": {"user_id": "cf37ab71-3dc4-44c3-ab9a-812c049074ad", "client_request_id": "5734ff1c-e453-4b2b-a3b4-ae1912f066d0"}, "amount": 999, "entity": "payment", "method": "wallet", "reward": null, "status": "captured", "wallet": "mobikwik", "card_id": null, "contact": "+919701779683", "captured": true, "currency": "INR", "order_id": "order_TfU79FtfLkwm1r", "created_at": 1790167928, "error_code": null, "error_step": null, "invoice_id": null, "base_amount": 999, "description": "Payment", "error_reason": null, "error_source": null, "acquirer_data": {"transaction_id": null}, "international": false, "refund_status": null, "amount_refunded": 0, "error_description": null}}}, "contains": ["payment"], "account_id": "acc_TNyNzof2KGZsna", "created_at": 1790167937}', true, NULL, '2026-09-23 12:52:18.980024+00', '2026-09-23 12:52:20.152+00'),
	('3dbadc9c-4a6d-4991-a196-61b6b1bb45b5', 'Tl2DqljE7raldN', 'payment.authorized', '{"event": "payment.authorized", "entity": "event", "payload": {"payment": {"entity": {"id": "pay_Tl2DfCUc3iusAS", "fee": null, "tax": null, "vpa": null, "bank": null, "email": "cardgame.review@gmail.com", "notes": {"coins": "500", "user_id": "5a12a78c-4a6b-489a-88f7-66e579c5e9e5", "package_id": "coins_500", "client_request_id": "5dc5cc3f-8554-4878-9963-eee42af94d2b"}, "amount": 8000, "entity": "payment", "method": "wallet", "status": "authorized", "wallet": "mobikwik", "card_id": null, "contact": "+919701779683", "captured": false, "currency": "INR", "order_id": "order_Tl2D4SzJlGQAJP", "created_at": 1791379714, "error_code": null, "error_step": null, "invoice_id": null, "description": "Pocket Stash - 500 Coins", "error_reason": null, "error_source": null, "acquirer_data": {"transaction_id": null}, "international": false, "refund_status": null, "amount_refunded": 0, "error_description": null}}}, "contains": ["payment"], "account_id": "acc_TNyNzof2KGZsna", "created_at": 1791379724}', true, NULL, '2026-10-07 13:28:47.885252+00', '2026-10-07 13:28:48.42+00'),
	('fc37cc2b-95c1-4a75-9339-b33693632ecf', 'Tl2DripjdvEkNu', 'payment.captured', '{"event": "payment.captured", "entity": "event", "payload": {"payment": {"entity": {"id": "pay_Tl2DfCUc3iusAS", "fee": 188, "tax": 28, "vpa": null, "bank": null, "email": "cardgame.review@gmail.com", "notes": {"coins": "500", "user_id": "5a12a78c-4a6b-489a-88f7-66e579c5e9e5", "package_id": "coins_500", "client_request_id": "5dc5cc3f-8554-4878-9963-eee42af94d2b"}, "amount": 8000, "entity": "payment", "method": "wallet", "reward": null, "status": "captured", "wallet": "mobikwik", "card_id": null, "contact": "+919701779683", "captured": true, "currency": "INR", "order_id": "order_Tl2D4SzJlGQAJP", "created_at": 1791379714, "error_code": null, "error_step": null, "invoice_id": null, "base_amount": 8000, "description": "Pocket Stash - 500 Coins", "error_reason": null, "error_source": null, "acquirer_data": {"transaction_id": null}, "international": false, "refund_status": null, "amount_refunded": 0, "error_description": null}}}, "contains": ["payment"], "account_id": "acc_TNyNzof2KGZsna", "created_at": 1791379725}', true, NULL, '2026-10-07 13:28:47.841916+00', '2026-10-07 13:28:49.148+00'),
	('95177043-b21a-4249-84bb-14b7bf2a1e11', 'U1erSR2ft8HonB', 'payment.authorized', '{"event": "payment.authorized", "entity": "event", "payload": {"payment": {"entity": {"id": "pay_U1er2r3gGeRJYP", "fee": null, "tax": null, "vpa": null, "bank": null, "email": "test4wielabs2@gmail.com", "notes": {"db_payment_id": "52fe9da2-d546-4c63-9c85-57aacf598521", "client_request_id": "9e577468-09f2-495a-9550-a57d7aaad64d"}, "amount": 945000, "entity": "payment", "method": "wallet", "status": "authorized", "wallet": "mobikwik", "card_id": null, "contact": "+919701779683", "captured": false, "currency": "INR", "order_id": null, "created_at": 1795009214, "error_code": null, "error_step": null, "invoice_id": null, "description": "Order for 1 item(s)", "error_reason": null, "error_source": null, "acquirer_data": {"transaction_id": null}, "international": false, "refund_status": null, "amount_refunded": 0, "error_description": null}}}, "contains": ["payment"], "account_id": "acc_TNyNzof2KGZsna", "created_at": 1795009237}', true, NULL, '2026-11-18 13:40:41.013777+00', '2026-11-18 13:40:41.339+00'),
	('9050fbf5-7c9a-4cf0-9703-3b30ced9b4a0', 'U1wnlwzbA1lWZg', 'payment.authorized', '{"event": "payment.authorized", "entity": "event", "payload": {"payment": {"entity": {"id": "pay_U1wnOcMrm9wfrt", "fee": null, "tax": null, "vpa": null, "bank": null, "email": "tester@gmail.com", "notes": {"db_payment_id": "98ad187f-15ee-4b6b-b0a5-8403db658645", "client_request_id": "611e5eec-2060-485e-ae41-88c15cfed072"}, "amount": 2025000, "entity": "payment", "method": "wallet", "status": "authorized", "wallet": "mobikwik", "card_id": null, "contact": "+919701779683", "captured": false, "currency": "INR", "order_id": null, "created_at": 1795072396, "error_code": null, "error_step": null, "invoice_id": null, "description": "Order for 1 item(s)", "error_reason": null, "error_source": null, "acquirer_data": {"transaction_id": null}, "international": false, "refund_status": null, "amount_refunded": 0, "error_description": null}}}, "contains": ["payment"], "account_id": "acc_TNyNzof2KGZsna", "created_at": 1795072417}', true, NULL, '2026-11-19 07:13:39.568498+00', '2026-11-19 07:13:40.27+00'),
	('4492c4d0-c711-404a-a804-8ad9abd1974b', 'U3XyFob28KwQWK', 'payment.authorized', '{"event": "payment.authorized", "entity": "event", "payload": {"payment": {"entity": {"id": "pay_U3XxzGZsRIhtbk", "fee": null, "tax": null, "vpa": null, "bank": null, "email": "tester@gmail.com", "notes": {"db_payment_id": "4a165752-4959-430e-8e1d-fef58aeed5be", "client_request_id": "99e4d390-1ceb-409d-8c39-e51fa3346b56"}, "amount": 900000, "entity": "payment", "method": "wallet", "status": "authorized", "wallet": "mobikwik", "card_id": null, "contact": "+919701779683", "captured": false, "currency": "INR", "order_id": null, "created_at": 1795421637, "error_code": null, "error_step": null, "invoice_id": null, "description": "Order for 1 item(s)", "error_reason": null, "error_source": null, "acquirer_data": {"transaction_id": null}, "international": false, "refund_status": null, "amount_refunded": 0, "error_description": null}}}, "contains": ["payment"], "account_id": "acc_TNyNzof2KGZsna", "created_at": 1795421652}', true, NULL, '2026-11-23 08:14:14.752225+00', '2026-11-23 08:14:15.404+00'),
	('5f9da2a7-4025-4818-88d5-b3f7e9919578', 'U3wQhbOFWpBGay', 'payment.authorized', '{"event": "payment.authorized", "entity": "event", "payload": {"payment": {"entity": {"id": "pay_U3wQYmo10dVZ3N", "fee": null, "tax": null, "vpa": null, "bank": null, "email": "test4wielabs2@gmail.com", "notes": {"db_payment_id": "550601d0-f543-4d3b-8a2c-3f1199720137", "client_request_id": "f585d799-b803-437d-a097-fb4b9297e4a1"}, "amount": 2000000, "entity": "payment", "method": "wallet", "status": "authorized", "wallet": "mobikwik", "card_id": null, "contact": "+919701779683", "captured": false, "currency": "INR", "order_id": null, "created_at": 1795507779, "error_code": null, "error_step": null, "invoice_id": null, "description": "Order for 1 item(s)", "error_reason": null, "error_source": null, "acquirer_data": {"transaction_id": null}, "international": false, "refund_status": null, "amount_refunded": 0, "error_description": null}}}, "contains": ["payment"], "account_id": "acc_TNyNzof2KGZsna", "created_at": 1795507787}', true, NULL, '2026-11-24 08:09:49.175416+00', '2026-11-24 08:09:49.803+00'),
	('4c6d108c-23d2-411a-b603-5d1a6f604cce', 'U6Hl2glWIYHgMB', 'payment.authorized', '{"event": "payment.authorized", "entity": "event", "payload": {"payment": {"entity": {"id": "pay_U6Hktmmun3cY4z", "fee": null, "tax": null, "vpa": null, "bank": null, "email": "tester@gmail.com", "notes": {"db_payment_id": "a7cf1643-77ad-4b34-93f8-8db62cd784da", "client_request_id": "a728f3ff-4822-4607-b0a1-1f344fd7f180"}, "amount": 1920000, "entity": "payment", "method": "wallet", "status": "authorized", "wallet": "mobikwik", "card_id": null, "contact": "+919701779683", "captured": false, "currency": "INR", "order_id": null, "created_at": 1796019568, "error_code": null, "error_step": null, "invoice_id": null, "description": "Order for 1 item(s)", "error_reason": null, "error_source": null, "acquirer_data": {"transaction_id": null}, "international": false, "refund_status": null, "amount_refunded": 0, "error_description": null}}}, "contains": ["payment"], "account_id": "acc_TNyNzof2KGZsna", "created_at": 1796019576}', true, NULL, '2026-11-30 06:19:38.68423+00', '2026-11-30 06:19:39.316+00');


--
-- Data for Name: rpc_rate_limits; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."rpc_rate_limits" ("bucket_key", "window_started_at", "request_count", "updated_at") VALUES
	('join_public_table:d79ddd16-87a4-46d6-bce9-32d786e853e9', '2026-08-06 13:48:59.384641+00', 1, '2026-08-06 13:48:59.384641+00'),
	('join_public_table:2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', '2026-08-06 13:49:19.59042+00', 1, '2026-08-06 13:49:19.59042+00'),
	('create_table:2b4780c6-edfc-47f6-b7df-8ddc1c8aaaab', '2026-08-06 13:51:38.042298+00', 1, '2026-08-06 13:51:38.042298+00'),
	('create_table:a92cba64-e500-4cf9-a978-c0f3eba59ef3', '2026-08-12 08:01:34.096894+00', 1, '2026-08-12 08:01:34.096894+00'),
	('create_table:d79ddd16-87a4-46d6-bce9-32d786e853e9', '2026-08-12 12:02:08.096599+00', 1, '2026-08-12 12:02:08.096599+00'),
	('join_public_table:43258ae6-597b-4ddd-9e62-8139f40273c9', '2026-08-14 07:20:41.300635+00', 1, '2026-08-14 07:20:41.300635+00');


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

SELECT pg_catalog.setval('"auth"."refresh_tokens_id_seq"', 330, true);


--
-- Name: backend_audit_log_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('"public"."backend_audit_log_id_seq"', 1, false);


--
-- Name: game_cards_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('"public"."game_cards_id_seq"', 4576, true);


--
-- Name: game_events_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('"public"."game_events_id_seq"', 1, false);


--
-- Name: players_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('"public"."players_id_seq"', 130, true);


--
-- PostgreSQL database dump complete
--

-- \unrestrict LMiasgwe0xEpw9ZXZLc7MK2mJLDAzXEr1KJKNfytXEMEdU022EfnrsPFUh7jJad

RESET ALL;
