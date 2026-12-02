


SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;


COMMENT ON SCHEMA "public" IS 'standard public schema';



CREATE EXTENSION IF NOT EXISTS "pg_stat_statements" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "pgcrypto" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "supabase_vault" WITH SCHEMA "vault";






CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA "extensions";





SET default_tablespace = '';

SET default_table_access_method = "heap";


CREATE TABLE IF NOT EXISTS "public"."draws" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "name" "text" NOT NULL,
    "master_id" "uuid" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "closed_at" timestamp with time zone,
    "closed_by" "uuid",
    CONSTRAINT "draws_name_check" CHECK ((("char_length"("name") >= 1) AND ("char_length"("name") <= 50)))
);


ALTER TABLE "public"."draws" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."lotteries" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "status" "text" NOT NULL,
    "started_by" "uuid" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "cancelled_by" "uuid",
    "cancelled_at" timestamp with time zone,
    "draw_id" "uuid" NOT NULL,
    CONSTRAINT "lotteries_status_check" CHECK (("status" = ANY (ARRAY['finished'::"text", 'cancelled'::"text"])))
);


ALTER TABLE "public"."lotteries" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."lottery_logs" (
    "id" bigint NOT NULL,
    "lottery_id" "uuid",
    "actor_id" "uuid",
    "action" "text" NOT NULL,
    "details" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "draw_id" "uuid",
    CONSTRAINT "lottery_logs_action_check" CHECK (("action" = ANY (ARRAY['user_registered'::"text", 'lottery_started'::"text", 'lottery_cancelled'::"text", 'result_email_sent'::"text", 'account_deleted'::"text", 'draw_created'::"text", 'draw_joined'::"text", 'draw_left'::"text", 'draw_closed'::"text"])))
);


ALTER TABLE "public"."lottery_logs" OWNER TO "postgres";


ALTER TABLE "public"."lottery_logs" ALTER COLUMN "id" ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME "public"."lottery_logs_id_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);



CREATE TABLE IF NOT EXISTS "public"."lottery_results" (
    "lottery_id" "uuid" NOT NULL,
    "giver_id" "uuid" NOT NULL,
    "receiver_id" "uuid" NOT NULL,
    CONSTRAINT "lottery_results_check" CHECK (("giver_id" <> "receiver_id"))
);


ALTER TABLE "public"."lottery_results" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."profiles" (
    "id" "uuid" NOT NULL,
    "username" "text",
    "email" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deleted_at" timestamp with time zone,
    "draw_id" "uuid",
    "joined_at" timestamp with time zone,
    CONSTRAINT "profiles_deleted_scrubbed" CHECK (((("deleted_at" IS NULL) AND ("username" IS NOT NULL) AND ("email" IS NOT NULL)) OR (("deleted_at" IS NOT NULL) AND ("username" IS NULL) AND ("email" IS NULL) AND ("draw_id" IS NULL))))
);


ALTER TABLE "public"."profiles" OWNER TO "postgres";


ALTER TABLE ONLY "public"."draws"
    ADD CONSTRAINT "draws_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."lotteries"
    ADD CONSTRAINT "lotteries_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."lottery_logs"
    ADD CONSTRAINT "lottery_logs_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."lottery_results"
    ADD CONSTRAINT "lottery_results_lottery_id_receiver_id_key" UNIQUE ("lottery_id", "receiver_id");



ALTER TABLE ONLY "public"."lottery_results"
    ADD CONSTRAINT "lottery_results_pkey" PRIMARY KEY ("lottery_id", "giver_id");



ALTER TABLE ONLY "public"."profiles"
    ADD CONSTRAINT "profiles_pkey" PRIMARY KEY ("id");



CREATE UNIQUE INDEX "draws_name_open_ci" ON "public"."draws" USING "btree" ("lower"("name")) WHERE ("closed_at" IS NULL);



CREATE UNIQUE INDEX "lotteries_single_active" ON "public"."lotteries" USING "btree" ("draw_id") WHERE ("status" = 'finished'::"text");



CREATE UNIQUE INDEX "profiles_username_ci" ON "public"."profiles" USING "btree" ("lower"("username"));



ALTER TABLE ONLY "public"."draws"
    ADD CONSTRAINT "draws_closed_by_fkey" FOREIGN KEY ("closed_by") REFERENCES "public"."profiles"("id");



ALTER TABLE ONLY "public"."draws"
    ADD CONSTRAINT "draws_master_id_fkey" FOREIGN KEY ("master_id") REFERENCES "public"."profiles"("id");



ALTER TABLE ONLY "public"."lotteries"
    ADD CONSTRAINT "lotteries_cancelled_by_fkey" FOREIGN KEY ("cancelled_by") REFERENCES "public"."profiles"("id");



ALTER TABLE ONLY "public"."lotteries"
    ADD CONSTRAINT "lotteries_draw_id_fkey" FOREIGN KEY ("draw_id") REFERENCES "public"."draws"("id");



ALTER TABLE ONLY "public"."lotteries"
    ADD CONSTRAINT "lotteries_started_by_fkey" FOREIGN KEY ("started_by") REFERENCES "public"."profiles"("id");



ALTER TABLE ONLY "public"."lottery_logs"
    ADD CONSTRAINT "lottery_logs_actor_id_fkey" FOREIGN KEY ("actor_id") REFERENCES "public"."profiles"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."lottery_logs"
    ADD CONSTRAINT "lottery_logs_draw_id_fkey" FOREIGN KEY ("draw_id") REFERENCES "public"."draws"("id");



ALTER TABLE ONLY "public"."lottery_logs"
    ADD CONSTRAINT "lottery_logs_lottery_id_fkey" FOREIGN KEY ("lottery_id") REFERENCES "public"."lotteries"("id");



ALTER TABLE ONLY "public"."lottery_results"
    ADD CONSTRAINT "lottery_results_giver_id_fkey" FOREIGN KEY ("giver_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."lottery_results"
    ADD CONSTRAINT "lottery_results_lottery_id_fkey" FOREIGN KEY ("lottery_id") REFERENCES "public"."lotteries"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."lottery_results"
    ADD CONSTRAINT "lottery_results_receiver_id_fkey" FOREIGN KEY ("receiver_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."profiles"
    ADD CONSTRAINT "profiles_draw_id_fkey" FOREIGN KEY ("draw_id") REFERENCES "public"."draws"("id");



ALTER TABLE "public"."draws" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."lotteries" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."lottery_logs" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."lottery_results" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."profiles" ENABLE ROW LEVEL SECURITY;




ALTER PUBLICATION "supabase_realtime" OWNER TO "postgres";


GRANT USAGE ON SCHEMA "public" TO "postgres";
GRANT USAGE ON SCHEMA "public" TO "anon";
GRANT USAGE ON SCHEMA "public" TO "authenticated";
GRANT USAGE ON SCHEMA "public" TO "service_role";





































































































































































GRANT ALL ON TABLE "public"."draws" TO "anon";
GRANT ALL ON TABLE "public"."draws" TO "authenticated";
GRANT ALL ON TABLE "public"."draws" TO "service_role";



GRANT ALL ON TABLE "public"."lotteries" TO "anon";
GRANT ALL ON TABLE "public"."lotteries" TO "authenticated";
GRANT ALL ON TABLE "public"."lotteries" TO "service_role";



GRANT ALL ON TABLE "public"."lottery_logs" TO "anon";
GRANT ALL ON TABLE "public"."lottery_logs" TO "authenticated";
GRANT ALL ON TABLE "public"."lottery_logs" TO "service_role";



GRANT ALL ON SEQUENCE "public"."lottery_logs_id_seq" TO "anon";
GRANT ALL ON SEQUENCE "public"."lottery_logs_id_seq" TO "authenticated";
GRANT ALL ON SEQUENCE "public"."lottery_logs_id_seq" TO "service_role";



GRANT ALL ON TABLE "public"."lottery_results" TO "anon";
GRANT ALL ON TABLE "public"."lottery_results" TO "authenticated";
GRANT ALL ON TABLE "public"."lottery_results" TO "service_role";



GRANT ALL ON TABLE "public"."profiles" TO "anon";
GRANT ALL ON TABLE "public"."profiles" TO "authenticated";
GRANT ALL ON TABLE "public"."profiles" TO "service_role";









ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "service_role";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "service_role";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "service_role";































