create table kisi (id uuid primary key, olusma timestamptz not null);

create table giris (
  saglayici text not null check (saglayici in ('google', 'apple')),
  ozet bytea not null,
  kisi uuid not null references kisi on delete cascade,
  primary key (saglayici, ozet),
  unique (kisi, saglayici));

create table giris_sayisi (ozet bytea primary key, bitis timestamptz not null);

create table cihaz (
  id uuid primary key,
  kisi uuid not null references kisi on delete cascade,
  jeton_ozeti bytea not null unique,
  platform text not null check (platform in ('android', 'ios')),
  olusma timestamptz not null,
  son_esitleme timestamptz);
create index on cihaz (kisi);

create table alan (
  id uuid primary key,
  tur text not null check (tur in ('kisisel', 'ortak')),
  olusma timestamptz not null,
  nesil uuid not null,
  iz bytea,
  son_sira bigint not null default 0,
  temizlenen_sira bigint not null default 0,
  bayt bigint not null default 0);

create table uyelik (
  alan uuid not null references alan on delete cascade,
  kisi uuid not null references kisi on delete cascade,
  primary key (alan, kisi));
create index on uyelik (kisi);

-- Etiketi boş satır kaydın işaretidir: silindi_ani doluysa silindi, boşsa canlandı.
create table deger (
  alan uuid not null references alan on delete cascade,
  kayit bytea not null check (octet_length(kayit) = 16),
  etiket bytea not null,
  zaman bigint not null,
  veri bytea,
  silindi_ani timestamptz,
  sira bigint not null,
  primary key (alan, kayit, etiket),
  unique (alan, sira),
  check ((octet_length(etiket) = 16 and veri is not null and silindi_ani is null)
      or (octet_length(etiket) = 0 and veri is null)));
-- İçerik şifreli olduğundan sıkışmaz; boşuna denenmesin.
alter table deger alter column veri set storage external;
create index on deger (silindi_ani) where silindi_ani is not null;
