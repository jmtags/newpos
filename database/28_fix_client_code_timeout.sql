-- Preserve all sequence digits when client codes reach CLT-1000 and beyond.
-- Run after database/27_add_government_soa_batches.sql.

create or replace function public.assign_client_code()
returns trigger
language plpgsql
set search_path = public, pg_temp
as $$
declare
  candidate_number text;
  candidate_code text;
begin
  loop
    candidate_number := nextval('public.client_code_seq')::text;
    candidate_code := 'CLT-' || lpad(candidate_number, greatest(3, length(candidate_number)), '0');

    exit when not exists (
      select 1 from public.clients where client_code = candidate_code
    );
  end loop;

  new.client_code := candidate_code;
  return new;
end;
$$;
