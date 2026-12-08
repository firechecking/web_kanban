-- 拖拽排序升级：已部署过旧版（含 migrate.sql）的项目，在 SQL Editor 执行本文件
-- 作用：tasks 增加 sort_order 字段，存量任务按 id 顺序初始化

alter table tasks add column if not exists sort_order double precision;
update tasks set sort_order = id where sort_order is null;
