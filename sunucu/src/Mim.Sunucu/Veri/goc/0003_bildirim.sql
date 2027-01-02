-- son_uyandirma: telefona içeriksiz uyandırmanın en son gittiği an.
alter table cihaz
  add bildirim_adresi text check (length(bildirim_adresi) between 1 and 4096),
  add haber boolean not null default true,
  add son_uyandirma timestamptz;
-- Adres uzun olabilir; sıralı dizine sığmaz.
create index on cihaz using hash (bildirim_adresi);

-- Telefonun hepsini aldığı son sıra.
create table ulasti (
  alan uuid not null references alan on delete cascade,
  cihaz uuid not null references cihaz on delete cascade,
  sira bigint not null,
  primary key (alan, cihaz));
create index on ulasti (cihaz);

-- Ondan ileride tek başına alınan kayıtlar: bildirimle gelen iş.
create table ulasti_kayit (
  alan uuid not null references alan on delete cascade,
  cihaz uuid not null references cihaz on delete cascade,
  kayit bytea not null check (octet_length(kayit) = 16),
  sira bigint not null,
  primary key (alan, cihaz, kayit));
create index on ulasti_kayit (cihaz);

-- Gidince silinir. deneme: kaç kez denendi; sonraki: en erken ne zaman denenecek.
create table bildirim (
  id bigint generated always as identity primary key,
  cihaz uuid not null references cihaz on delete cascade,
  alan uuid not null references alan on delete cascade,
  tur text not null check (tur in ('is', 'haber', 'sessiz', 'uyan')),
  kayit bytea,
  sira bigint,
  veri bytea,
  deneme int not null default 0,
  sonraki timestamptz not null,
  olusma timestamptz not null,
  check (tur in ('is', 'haber') and kayit is not null and sira is not null and veri is not null
      or tur in ('sessiz', 'uyan') and kayit is null and sira is null and veri is null));
create index on bildirim (cihaz);
create index on bildirim (alan);
-- Uyandırma içerik taşımaz; bekleyen varken ikincisi gerekmez.
create unique index on bildirim (cihaz) where tur = 'uyan';
