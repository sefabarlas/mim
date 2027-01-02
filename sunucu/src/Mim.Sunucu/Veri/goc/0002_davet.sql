-- Gizlinin kendisi sunucuya hiç gelmez; yalnız ondan türeyen kanıtın özeti durur.
-- Davet kullanılınca veya süresi dolunca sarili ve onizleme boşalır.
create table davet (
  no uuid primary key,
  alan uuid not null unique references alan on delete cascade,
  kanit_ozeti bytea not null check (octet_length(kanit_ozeti) = 32),
  sarili bytea,
  onizleme bytea,
  bitis timestamptz not null,
  katilan uuid references kisi on delete cascade);
