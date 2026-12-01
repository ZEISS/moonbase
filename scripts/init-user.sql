DO $$
BEGIN
   IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = 'user') THEN
      CREATE USER "user" WITH PASSWORD 'pass' SUPERUSER;
   ELSE
      ALTER USER "user" WITH PASSWORD 'pass' SUPERUSER;
   END IF;
END
$$;
