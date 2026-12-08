# 任务看板（GitHub Pages + Supabase）

一个极简的三列任务看板（待办 / 进行中 / 已完成），专为以下场景设计：

- **手机 / 电脑**：登录后编辑任务
- **Kindle**：全屏常亮展示，免打字登录，自动实时刷新
- 数据存在 Supabase（免费额度足够），GitHub Pages 只托管一个静态 `index.html`

## 工作原理

- **鉴权**：Supabase 邮箱+密码登录，数据库开启行级安全（RLS），未登录用户即使拿到页面代码和 anon key 也读不到任何数据。
- **实时更新**：页面每 4 秒轮询一次数据库，数据有变化才重绘（Kindle 友好，不依赖 WebSocket）。
- **防多设备覆盖**：每次操作只更新单行数据（添加/移动/删除都是行级操作），不存在“整板保存互相覆盖”的问题。
- **Kindle 免打字登录**：在已登录的设备上点「Kindle链接」，会生成一个带 refresh token 的链接，Kindle 打开一次即完成登录。**该链接等于账号钥匙，不要泄露。**
- **屏幕常亮**：手机/电脑使用 Wake Lock API 自动保持亮屏；Kindle 浏览器不支持该 API，需在 Kindle 系统里关闭自动休眠（见下文）。

## 部署步骤

### 1. 创建 Supabase 项目（免费）

1. 注册 https://supabase.com ，新建一个项目（记住数据库密码，区域选 Singapore 延迟较低）。
2. 项目创建后，进入 **SQL Editor**，粘贴执行本仓库的 `setup.sql`。
3. 进入 **Authentication → Users → Add user**，创建你的登录账号（邮箱+密码）。
4. 进入 **Authentication → Sign In / Providers**（或 Settings），**关闭 "Allow new users to sign up"**，防止陌生人注册。
5. 进入 **Project Settings → API**，复制 `Project URL` 和 `anon public key`。

### 2. 填写配置

打开 `index.html`，修改顶部：

```js
var CONFIG = {
  SUPABASE_URL: 'https://你的项目.supabase.co',
  SUPABASE_ANON_KEY: '你的 anon key',
  POLL_MS: 4000
};
```

> anon key 写在公开页面里是安全的：RLS 已保证只有登录用户能读写数据。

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

- **手机/电脑**：打开网址 → 登录 → 直接编辑。页面会自动保持亮屏；点「全屏」可进入全屏。
- **Kindle**：
  1. 在电脑/手机登录后点「Kindle链接」，复制生成的链接；
  2. 把链接发送到 Kindle（微信/邮件/手动输入均可，只需一次）；
  3. 用 Kindle 的「实验性浏览器」打开该链接，自动进入看板模式并登录。
  4. 以后每次直接打开书签即可（会话已保存在 Kindle 上）。

## 关于 Kindle 常亮

网页无法阻止 Kindle 自动休眠（浏览器不支持 Wake Lock）。可选办法：

- 部分机型：**设置 → 设备选项** 中有休眠/屏保相关选项；
- 多数机型需要隐藏调试命令：在 Kindle 搜索栏输入 `;debugOn` 回车，再输入 `;ds` 回车可禁用屏保（`;debugOff` 关闭调试模式，重启后可能需重设，具体视固件版本而定）；
-  simplest：Kindle 插着电源放桌面，休眠后按一下电源键唤醒，页面会继续保持最新数据。

## 常见问题

- **页面显示“同步失败”**：检查网络；若 Kindle 上频繁出现，可把 `POLL_MS` 调大到 8000。
- **Kindle 链接失效**：refresh token 长期有效，但若退出登录或改密码会失效，重新生成一次即可。
- **想清空所有任务**：在 Supabase 的 Table Editor 里删除行，或执行 `truncate tasks restart identity;`。
