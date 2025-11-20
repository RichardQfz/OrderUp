# 🚚 Food Van Order System

一个现代化的餐车点单系统，支持顾客在线点餐、厨房实时显示订单，基于信任模式（先下单后付款）。

## ✨ 核心功能

### 顾客端
- 📱 响应式菜单浏览
- 🛒 购物车管理
- ⚙️ 菜品选项配置（熟度、加料等）
- 📝 输入姓名提交订单
- 🔔 订单准备好的浏览器推送通知
- 🌐 中英双语切换
- 📲 PWA 支持 - 可添加到主屏幕

### 厨房端 KDS (Kitchen Display System)
- 🔴 实时订单同步（Supabase Realtime）
- 📊 看板式订单管理（New → Cooking → Ready → Completed）
- 🔔 新订单提示音
- ⏰ 订单等待时长显示
- 👨‍🍳 一键更新订单状态

## 🛠 技术栈

- **前端**: Vue 3 + Vite
- **UI**: Tailwind CSS + DaisyUI
- **后端/数据库**: Supabase (PostgreSQL + Realtime)
- **国际化**: Vue I18n
- **路由**: Vue Router
- **PWA**: Vite PWA Plugin
- **部署**: Vercel / Netlify

## 📦 快速开始

### 1. 安装依赖

\`\`\`bash
npm install
\`\`\`

### 2. 配置 Supabase

#### 2.1 创建 Supabase 项目

1. 访问 [Supabase](https://supabase.com)
2. 创建新项目
3. 等待数据库初始化完成

#### 2.2 运行数据库脚本

1. 在 Supabase Dashboard，进入 `SQL Editor`
2. 复制 `supabase-schema.sql` 的全部内容
3. 粘贴并运行

这会创建：
- `menu` 表（菜单）
- `orders` 表（订单）
- 示例菜单数据
- 索引和触发器
- 启用 Realtime 功能

#### 2.3 获取 API 密钥

在 Supabase Dashboard 的 `Settings` → `API`：
- 复制 `Project URL`
- 复制 `anon public` key

#### 2.4 配置环境变量

创建 `.env` 文件：

\`\`\`bash
cp .env.example .env
\`\`\`

编辑 `.env`，填入你的 Supabase 信息：

\`\`\`env
VITE_SUPABASE_URL=https://your-project.supabase.co
VITE_SUPABASE_ANON_KEY=your-anon-key-here
\`\`\`

### 3. 启动开发服务器

\`\`\`bash
npm run dev
\`\`\`

访问:
- 顾客端菜单: `http://localhost:5173/`
- 购物车: `http://localhost:5173/cart`
- 厨房端: `http://localhost:5173/kitchen`

## 🚀 部署到 Vercel

### 方式一：通过 Git 仓库部署（推荐）

1. 将代码推送到 GitHub/GitLab
2. 访问 [Vercel](https://vercel.com)
3. 点击 "Import Project"
4. 选择你的仓库
5. 添加环境变量：
   - `VITE_SUPABASE_URL`
   - `VITE_SUPABASE_ANON_KEY`
6. 点击 Deploy

### 方式二：使用 Vercel CLI

\`\`\`bash
# 安装 Vercel CLI
npm i -g vercel

# 构建项目
npm run build

# 部署
vercel --prod
\`\`\`

部署时会提示输入环境变量。

## 🚀 部署到 Netlify

### 方式一：通过 Git 仓库

1. 访问 [Netlify](https://netlify.com)
2. 点击 "Add new site" → "Import an existing project"
3. 选择你的 Git 仓库
4. 构建设置：
   - Build command: `npm run build`
   - Publish directory: `dist`
5. 添加环境变量：
   - `VITE_SUPABASE_URL`
   - `VITE_SUPABASE_ANON_KEY`
6. 点击 Deploy

### 方式二：使用 Netlify CLI

\`\`\`bash
# 安装 Netlify CLI
npm i -g netlify-cli

# 构建项目
npm run build

# 部署
netlify deploy --prod
\`\`\`

## 📱 PWA 使用

部署到 HTTPS 域名后，用户可以：

1. **iOS (Safari)**
   - 点击分享按钮
   - 选择"添加到主屏幕"
   - 像原生 App 一样使用

2. **Android (Chrome)**
   - 会自动弹出安装提示
   - 或点击菜单 → "添加到主屏幕"

3. **Desktop (Chrome/Edge)**
   - 地址栏右侧会出现安装图标
   - 点击即可安装为桌面应用

## 🔔 浏览器推送通知

系统会在以下情况发送通知：

1. **厨房端**: 收到新订单时播放提示音并显示通知
2. **顾客端**: 订单状态变为 "Ready" 时尝试发送通知（需要权限）

用户首次使用时会请求通知权限。

## 📂 项目结构

\`\`\`
food-van-app/
├── public/              # 静态资源
├── src/
│   ├── components/      # Vue 组件
│   │   └── InstallPrompt.vue  # PWA 安装提示
│   ├── views/           # 页面视图
│   │   ├── CustomerMenu.vue   # 顾客端菜单
│   │   ├── Cart.vue           # 购物车
│   │   └── KitchenDisplay.vue # 厨房显示系统
│   ├── router/          # 路由配置
│   ├── i18n/            # 国际化
│   ├── lib/
│   │   └── supabase.js  # Supabase 客户端
│   ├── App.vue          # 根组件
│   ├── main.js          # 入口文件
│   └── style.css        # 全局样式
├── supabase-schema.sql  # 数据库结构
├── .env.example         # 环境变量模板
└── README.md
\`\`\`

## 🎨 自定义主题

DaisyUI 主题可以在 `tailwind.config.js` 中修改：

\`\`\`js
daisyui: {
  themes: ["light", "dark", "cupcake", "cyberpunk"], // 可选更多主题
}
\`\`\`

## 📝 数据库结构

### menu 表
- `id`: 菜品 ID
- `name`: 菜品名称
- `category`: 分类（Mains, Sides, Drinks, Desserts）
- `price`: 价格
- `image_url`: 图片链接
- `is_available`: 是否可售
- `config`: JSONB 配置（选项）

### orders 表
- `id`: 订单号（从 1000 开始）
- `customer_name`: 顾客名字
- `status`: 状态（new, cooking, ready, completed）
- `total_price`: 总价
- `items`: JSONB 订单明细
- `created_at`: 创建时间

## 🛡️ 安全建议

1. **RLS (Row Level Security)**: 在 Supabase 中启用 RLS 限制访问
2. **环境变量**: 永远不要将 `.env` 提交到 Git
3. **API 限流**: 在 Supabase 中配置 API 限流
4. **HTTPS**: 生产环境必须使用 HTTPS

## 🎯 业务流程

1. **顾客**:
   - 扫码/NFC 访问菜单 → 选购 → 输入姓名 → 提交订单
   - 收到订单号 → 等待通知

2. **厨房**:
   - 收到新订单提醒 → 点击"开始制作"
   - 制作完成 → 点击"完成" → 订单进入待取餐
   - 叫号 → 顾客取餐并付款 → 点击"完成取餐"

## 🔧 常见问题

### Q: 如何添加新菜品？
A: 在 Supabase Dashboard → Table Editor → menu，直接添加新行。

### Q: 如何修改菜单分类？
A: 编辑 `src/i18n/index.js` 中的 `menu.category` 翻译。

### Q: 订单号从多少开始？
A: 默认从 1000 开始，可在 `supabase-schema.sql` 中修改。

### Q: 如何禁用某个菜品？
A: 将 `is_available` 设为 `false`。

## 📄 License

MIT

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

---

**Built with ❤️ for Food Truck Owners**
