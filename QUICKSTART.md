# 🚀 快速入门指南

这是一个 5 分钟快速上手指南。

## 第 1 步：配置 Supabase（2 分钟）

1. 访问 https://supabase.com 并登录
2. 点击 "New Project"
3. 填写项目信息：
   - Name: `food-van` (或任意名称)
   - Database Password: (设置一个强密码)
   - Region: 选择离你最近的区域
4. 点击 "Create new project"，等待约 1-2 分钟初始化

## 第 2 步：导入数据库（1 分钟）

1. 在 Supabase Dashboard，点击左侧 "SQL Editor"
2. 点击 "New query"
3. 复制项目根目录的 `supabase-schema.sql` 文件的**全部内容**
4. 粘贴到编辑器
5. 点击右下角 "Run" 按钮
6. 看到 "Success" 提示即可

## 第 3 步：获取 API 密钥（1 分钟）

1. 在 Supabase Dashboard，点击左侧 "Settings" → "API"
2. 找到以下两项并复制：
   - **Project URL**: `https://xxxxx.supabase.co`
   - **anon public key**: `eyJhbGc...` (很长的一串)

## 第 4 步：配置本地环境（1 分钟）

1. 在项目根目录创建 `.env` 文件：

```bash
cp .env.example .env
```

2. 用文本编辑器打开 `.env`，粘贴你的信息：

```env
VITE_SUPABASE_URL=https://你的项目.supabase.co
VITE_SUPABASE_ANON_KEY=你的anon-key
```

3. 保存文件

## 第 5 步：启动项目（30 秒）

```bash
# 如果还没安装依赖
npm install

# 启动开发服务器
npm run dev
```

浏览器会自动打开 http://localhost:5173

## 🎉 完成！

现在你可以：

- **顾客端**: http://localhost:5173/ - 浏览菜单，加入购物车
- **购物车**: http://localhost:5173/cart - 提交订单
- **厨房端**: http://localhost:5173/kitchen - 管理订单（建议在另一个浏览器窗口打开）

## 📱 测试流程

### 模拟顾客点单：

1. 打开 http://localhost:5173/
2. 点击任意菜品 → 选择选项 → 加入购物车
3. 点击右上角购物车图标
4. 输入你的名字（比如 "Tom"）
5. 点击 "Place Order"
6. 你会收到一个订单号（比如 #1000）

### 模拟厨房接单：

1. 打开 http://localhost:5173/kitchen（新标签页）
2. 你会看到刚才的订单出现在 "New Orders" 列
3. 点击 "Start Cooking" → 订单移动到 "Cooking" 列
4. 点击 "Ready" → 订单移动到 "Ready for Pickup" 列（会闪烁）
5. 点击 "Complete" → 订单完成，从列表消失

## 🔧 常见问题

### Q: 页面显示 "Missing Supabase environment variables"
A: 检查 `.env` 文件是否创建，并且填写了正确的 URL 和 Key

### Q: 菜单为空
A: 确保你运行了 `supabase-schema.sql` 脚本

### Q: 订单提交后厨房端没反应
A:
1. 检查浏览器控制台是否有错误
2. 确认 Supabase 的 Realtime 功能已启用（运行 SQL 脚本会自动启用）

### Q: 想修改菜单数据
A: 去 Supabase Dashboard → Table Editor → menu 表，直接编辑

## 下一步

准备好部署到线上了吗？查看 [README.md](./README.md) 的部署章节。

---

遇到问题？欢迎提 Issue！
