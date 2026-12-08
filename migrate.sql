-- 旧版升级：已按旧 setup.sql 建过 tasks 表的项目，在 SQL Editor 执行本文件
-- 作用：新增 boards 表、tasks 增加 content 和 board_id 列，已有任务自动归入「默认」看板

create table if not exists boards (
  id         bigint generated always as identity primary key,
  name       text not null,
  created_at timestamptz not null default now()
);

alter table boards enable row level security;
create policy "authenticated full access boards"
  on boards for all to authenticated using (true) with check (true);

alter table tasks add column if not exists content text;
alter table tasks add column if not exists board_id bigint references boards(id) on delete cascade;

-- 建一个「默认」看板，把存量任务都挂进去
insert into boards (name) select '默认' where not exists (select 1 from boards);
update tasks set board_id = (select id from boards order by id limit 1) where board_id is null;
alter table tasks alter column board_id set not null;
