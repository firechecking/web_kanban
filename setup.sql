-- 在 Supabase 项目的 SQL Editor 中执行本文件（只需执行一次）

-- 任务表：每条任务一行，多设备编辑不同任务互不影响
create table if not exists tasks (
  id         bigint generated always as identity primary key,
  title      text not null,
  status     text not null default 'todo' check (status in ('todo', 'doing', 'done')),
  created_at timestamptz not null default now()
);

-- 开启行级安全：anon key 公开也无所谓，未登录用户读写都会被拒绝
alter table tasks enable row level security;

-- 只允许“已登录用户”读写（你自己）
create policy "authenticated users have full access"
  on tasks for all
  to authenticated
  using (true)
  with check (true);
