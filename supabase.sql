-- ============================================================
-- Financial Tracker - setup database (jalankan SEKALI di Supabase > SQL Editor)
-- ============================================================

create table if not exists public.tx (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  kind text not null check (kind in ('inc','exp')),
  date date not null,
  amount bigint not null check (amount > 0),
  category text,
  source text,
  note text,
  raw text,
  auto boolean not null default false,
  created_at timestamptz not null default now()
);
create index if not exists tx_user_date on public.tx (user_id, date desc);
create index if not exists tx_user_created on public.tx (user_id, created_at);

create table if not exists public.kv (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  key text not null,
  value jsonb not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, key)
);

create table if not exists public.ingest_tokens (
  user_id uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  token text not null unique
);

-- Keamanan: setiap tabel hanya bisa dibaca/diubah oleh pemilik akunnya
alter table public.tx enable row level security;
alter table public.kv enable row level security;
alter table public.ingest_tokens enable row level security;

drop policy if exists "own tx" on public.tx;
create policy "own tx" on public.tx for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
drop policy if exists "own kv" on public.kv;
create policy "own kv" on public.kv for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
drop policy if exists "own token" on public.ingest_tokens;
create policy "own token" on public.ingest_tokens for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Izin akses API: hanya pengguna yang sudah login (authenticated) yang boleh menyentuh tabel.
-- (Dibutuhkan bila opsi "Grant API access to new tables automatically" dimatikan; aman bila dinyalakan.)
grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on public.tx, public.kv, public.ingest_tokens to authenticated;

-- Pintu masuk untuk auto-catat (dipanggil Shortcut iPhone dengan token rahasia)
create or replace function public.ingest(p_token text, p_raw text, p_title text default null)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  uid uuid; txt text; m text[]; num text; amt bigint; k text;
  cat text; src text; rules jsonb; r jsonb; kw text; hit boolean := false;
  d date := (now() at time zone 'Asia/Jakarta')::date;
begin
  select user_id into uid from ingest_tokens where token = p_token;
  if uid is null then
    return jsonb_build_object('ok', false, 'msg', 'Token tidak valid');
  end if;

  txt := trim(coalesce(p_title, '') || ' ' || coalesce(p_raw, ''));
  if txt = '' then
    return jsonb_build_object('ok', false, 'msg', 'Teks notifikasi kosong');
  end if;

  -- abaikan OTP/promo
  if lower(txt) ~ '(otp|kode verifikasi|jangan berikan|promo|diskon|voucher)'
     and lower(txt) !~ '(berhasil|transaksi|pembayaran|transfer)' then
    return jsonb_build_object('ok', false, 'msg', 'Diabaikan (bukan transaksi)');
  end if;

  -- cari nominal: "Rp 25.000", "Rp25.000,00", "IDR 25,000.00"
  m := regexp_match(txt, '(?i)\m(?:rp|idr)\.?\s*([0-9][0-9.,]*)');
  if m is null then
    return jsonb_build_object('ok', false, 'msg', 'Nominal tidak ditemukan');
  end if;
  num := regexp_replace(m[1], '[.,]+$', '');
  if num ~ '[.,][0-9]{1,2}$' then
    num := regexp_replace(num, '[.,][0-9]{1,2}$', '');
  end if;
  num := regexp_replace(num, '[^0-9]', '', 'g');
  if num = '' or length(num) > 13 then
    return jsonb_build_object('ok', false, 'msg', 'Nominal tidak valid');
  end if;
  amt := num::bigint;
  if amt <= 0 then
    return jsonb_build_object('ok', false, 'msg', 'Nominal tidak valid');
  end if;

  -- cegah dobel (notifikasi yang sama dalam 2 menit)
  if exists (select 1 from tx where user_id = uid and raw = txt
             and created_at > now() - interval '2 minutes') then
    return jsonb_build_object('ok', true, 'msg', 'Sudah tercatat sebelumnya');
  end if;

  k := case when lower(txt) ~ '(diterima|menerima|dana masuk|uang masuk|transfer masuk|kredit|refund|cashback|gaji|received|credited)'
            then 'inc' else 'exp' end;

  cat := 'other';
  select value into rules from kv where user_id = uid and key = 'rules';
  if k = 'exp' and rules is not null and jsonb_typeof(rules) = 'array' then
    for r in select value from jsonb_array_elements(rules) loop
      foreach kw in array string_to_array(lower(coalesce(r->>'k', '')), ',') loop
        kw := trim(kw);
        if kw <> '' and position(kw in lower(txt)) > 0 then
          cat := coalesce(nullif(r->>'c', ''), 'other'); hit := true; exit;
        end if;
      end loop;
      exit when hit;
    end loop;
  end if;
  src := case when lower(txt) ~ '(gaji|salary|payroll)' then 'Gaji' else 'Lainnya' end;

  insert into tx (user_id, kind, date, amount, category, source, note, raw, auto)
  values (uid, k, d, amt,
          case when k = 'exp' then cat end,
          case when k = 'inc' then src end,
          left(txt, 140), txt, true);

  return jsonb_build_object('ok', true, 'msg',
    (case when k = 'exp' then 'Pengeluaran Rp ' else 'Pemasukan Rp ' end)
    || replace(to_char(amt, 'FM999,999,999,999,999'), ',', '.') || ' tercatat');
end;
$$;

revoke all on function public.ingest(text, text, text) from public;
grant execute on function public.ingest(text, text, text) to anon, authenticated;
