# 任务看板（GitHub Pages + Supabase）

一个极简的三列任务看板（待办 / 进行中 / 已完成），专为以下场景设计：

- **多张看板**：可创建多张看板（如工作、生活），顶部标签切换
- **任务详情**：任务除了标题还支持详细内容（content）；点击卡片弹出详情弹窗，编辑模式下可直接在弹窗里修改标题和内容，看板模式下为只读查看
- **手机 / 电脑**：登录后编辑任务
- **Kindle**：全屏常亮展示，登录后自动实时刷新
- 数据存在 Supabase（免费额度足够），GitHub Pages 只托管一个静态 `index.html`

## 工作原理

- **鉴权**：Supabase 邮箱+密码登录，数据库开启行级安全（RLS），未登录用户即使拿到页面代码和 Publishable key 也读不到任何数据。
- **实时更新**：页面按设置的间隔轮询数据库（默认 4 秒，可在「设置」中调整；设为 0 则关闭自动刷新，用状态栏的「刷新」按钮手动更新，Kindle 省电场景适用），数据有变化才重绘（老设备友好，不依赖 WebSocket）。
- **防多设备覆盖**：每次操作只更新单行数据（添加/移动/删除都是行级操作），不存在“整板保存互相覆盖”的问题。
- **屏幕常亮**：支持 Wake Lock API 的设备自动保持亮屏；不支持的设备（如安卓 4.4 的 Kindle）在系统设置里关闭休眠即可。

## 部署步骤

### 1. 创建 Supabase 项目（免费）

1. 注册 https://supabase.com ，新建一个项目（记住数据库密码，区域选 Singapore 延迟较低）。
2. 项目创建后，进入 **SQL Editor**，粘贴执行本仓库的 `setup.sql`。
   （如果是从旧版本升级：建过 tasks 表的执行 `migrate.sql`；已有多看看板功能的执行 `migrate2.sql` 增加排序字段。）
3. 进入 **Authentication → Users → Add user**，创建你的登录账号（邮箱+密码）。
4. 进入 **Authentication → Sign In / Providers**（或 Settings），**关闭 "Allow new users to sign up"**，防止陌生人注册。
5. 进入 **Project Settings → API**，复制 `Project URL` 和 **Publishable key**（`sb_publishable_...`，即旧版的 anon key；注意不要复制 Secret key，那个绝不能公开）。

### 2. 填写配置

打开 `index.html`，修改顶部：

```js
var CONFIG = {
  SUPABASE_URL: 'https://你的项目.supabase.co',
  SUPABASE_ANON_KEY: '你的 Publishable key'
};
```

轮询间隔、字体大小等运行时参数登录后在页面「设置」里调整，无需改代码。

> Publishable key（旧称 anon key）写在公开页面里是安全的：它只是项目标识符，RLS 已保证只有登录用户能读写数据。需要保密的只有 Secret key 和你的登录密码。

### 3. 部署到 GitHub Pages

```bash
git init
git add index.html setup.sql README.md
git commit -m "kanban"
git branch -M main
git remote add origin git@github.com:你的用户名/仓库名.git
git push -u origin main
```

然后在仓库 **Settings → Pages** 中选择 `main` 分支根目录，保存后访问
`https://你的用户名.github.io/仓库名/`。

> 免费版 GitHub Pages 要求仓库为 public（代码可见，但数据受密码保护）。
> 若有 GitHub Pro，可用私有仓库。

### 4. 各设备使用

- **手机/电脑**：打开网址 → 登录 → 直接编辑。顶部标签切换/新建看板；任务可填标题和详细内容；**按住卡片左侧的 ≡ 手柄拖动**（电脑也可直接按住卡片拖）可在三列之间移动、也可在列内上下排序；页面会自动保持亮屏；点「全屏」可进入全屏。
- **Kindle（安卓系统）**：用浏览器打开网址 → 登录（会话会保存在本机，以后打开自动登录）→ 点「看板模式」（或直接用带 `?mode=board` 的网址收藏为书签）。看板模式下顶栏和标签栏全部隐藏，只保留三列看板和底部状态栏，退回编辑点状态栏右侧的「退出看板」小按钮。
  - 直达某张看板的书签格式：`https://你的用户名.github.io/仓库名/?mode=board&board=看板id`（看板 id 在 Supabase 的 Table Editor → boards 表里查看）。
  - 任务卡片上的详细内容只显示一行（超出省略），点卡片可弹窗查看完整内容（看板模式下弹窗为只读）。

## 关于 Kindle（安卓 4.4）的说明

- **全屏**：安卓 4.4 的 WebView 不支持网页全屏 API，页面上的「全屏」按钮会自动隐藏。可用浏览器自带的全屏/沉浸模式代替（如 Via 浏览器设置里有全屏选项）。
- **横屏**：Kindle 系统不让浏览器横屏时，点页面上的「旋转」按钮即可——它用 CSS 把整个页面转 90°，再点一次换方向（90° → 270° → 正常），选择会被记住，刷新后保持。
- **常亮**：Wake Lock API 在安卓 4.4 上不可用，需在系统设置中关闭休眠：**设置 → 显示 → 休眠** 选最长时间；或在 **设置 → 开发者选项** 里打开「不锁定屏幕」（充电时保持唤醒），然后插着电源使用。
- **按钮图标**：移动/删除按钮已改用 `<` `>` `X` 纯字符，老设备字体也能正常显示。

## 常见问题

- **页面显示“同步失败”**：检查网络；若 Kindle 上频繁出现，可把 `POLL_MS` 调大到 8000。
- **Kindle 上需要重新登录**：退出登录或修改密码后旧会话会失效，重新登录一次即可。
- **想清空所有任务**：在 Supabase 的 Table Editor 里删除行，或执行 `truncate tasks restart identity;`。
