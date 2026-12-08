-- 全新安装：在 Supabase 项目的 SQL Editor 中执行本文件（只需执行一次）
-- 已有旧版部署请改用 migrate.sql

-- 看板表（工作、生活等多张看板）
create table if not exists boards (
  id         bigint generated always as identity primary key,
  name       text not null,
  created_at timestamptz not null default now()
);

-- 任务表：每条任务一行，多设备编辑不同任务互不影响
create table if not exists tasks (
  id         bigint generated always as identity primary key,
  board_id   bigint not null references boards(id) on delete cascade,
  title      text not null,
  content    text,
  status     text not null default 'todo' check (status in ('todo', 'doing', 'done')),
  sort_order double precision not null default 1,
  created_at timestamptz not null default now()
);

-- 开启行级安全：Publishable key 公开也无所谓，未登录用户读写都会被拒绝
alter table boards enable row level security;
alter table tasks enable row level security;

-- 只允许“已登录用户”读写（你自己）
create policy "authenticated full access boards"
  on boards for all to authenticated using (true) with check (true);
create policy "authenticated full access tasks"
  on tasks for all to authenticated using (true) with check (true);
