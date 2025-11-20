-- 更新菜单数据脚本
-- 在 Supabase SQL Editor 中运行此脚本以更新菜单

-- 1. 清空现有菜单数据
DELETE FROM menu;

-- 2. 重置菜单表的自增序列
ALTER SEQUENCE menu_id_seq RESTART WITH 1;

-- 3. 插入新菜单数据
INSERT INTO menu (name, category, price, image_url, is_available, config) VALUES
-- Mains (主食)
('Fried Chicken / 炸鸡', 'Mains', 12.00, 'https://images.unsplash.com/photo-1626082927389-6cd097cdc6ec?w=400', true,
  '{"options": [
    {"name": "Flavor / 口味", "type": "select", "choices": ["Original / 原味", "Honey Mustard / 蜂蜜芥末", "Cheese Snow / 芝士雪花", "Korean Spicy / 韩式辣酱"]},
    {"name": "Sauce / 酱料", "type": "multiselect", "choices": [
      {"name": "Ketchup / 番茄酱", "price": 0},
      {"name": "Mayonnaise / 蛋黄酱", "price": 0}
    ]}
  ]}'::jsonb),

('Braised Pork Rice / 猪脚饭', 'Mains', 15.00, 'https://images.unsplash.com/photo-1603073163308-9b850b2e6c11?w=400', true,
  '{"options": [
    {"name": "Note / 备注", "type": "select", "choices": ["With Bok Choy & Egg / 配青菜和卤蛋", "Extra Egg (+$2) / 加卤蛋"]}
  ]}'::jsonb),

('Curry Beef Rice / 咖喱土豆牛肉饭', 'Mains', 15.00, 'https://images.unsplash.com/photo-1585032226651-759b368d7246?w=400', true,
  '{"options": [
    {"name": "Spice Level / 辣度", "type": "select", "choices": ["Mild / 微辣", "Medium / 中辣", "Spicy / 辣"]},
    {"name": "Note / 备注", "type": "select", "choices": ["With Bok Choy & Egg / 配青菜和卤蛋", "Extra Egg (+$2) / 加卤蛋"]}
  ]}'::jsonb),

('Cold Noodles with Chicken / 鸡丝凉面', 'Mains', 12.00, 'https://images.unsplash.com/photo-1582878826629-29b7ad1cdc43?w=400', true,
  '{"options": [
    {"name": "Spice Level / 辣度", "type": "select", "choices": ["No Spicy / 不辣", "Mild / 微辣", "Medium / 中辣", "Extra Spicy / 特辣"]}
  ]}'::jsonb),

-- Combo Meals (套餐)
('Combo Meal / 套餐', 'Combos', 18.00, 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=400', true,
  '{"options": [
    {"name": "Main Dish / 主食", "type": "select", "choices": ["Fried Chicken / 炸鸡", "Braised Pork Rice / 猪脚饭", "Curry Beef Rice / 咖喱牛肉饭", "Cold Noodles / 鸡丝凉面"]},
    {"name": "Drink / 饮料", "type": "select", "choices": ["Coke / 可乐", "Sprite / 雪碧", "Juice / 果汁", "Water / 水"]},
    {"name": "Note / 备注", "type": "select", "choices": ["Includes Wood Ear Salad / 含凉拌木耳"]}
  ]}'::jsonb),

-- Sides (小吃)
('French Fries / 薯条', 'Sides', 5.00, 'https://images.unsplash.com/photo-1573080496219-bb080dd4f877?w=400', true,
  '{"options": [
    {"name": "Size / 大小", "type": "select", "choices": ["Regular / 普通", "Large (+$2) / 大份"]}
  ]}'::jsonb),

('Sweet Potato Fries / 地瓜条', 'Sides', 6.00, 'https://images.unsplash.com/photo-1630384082777-f86be9f0cdbb?w=400', true,
  '{"options": [
    {"name": "Size / 大小", "type": "select", "choices": ["Regular / 普通", "Large (+$2) / 大份"]}
  ]}'::jsonb),

('Takoyaki / 章鱼小丸子', 'Sides', 8.00, 'https://images.unsplash.com/photo-1625398407796-82650a8c135f?w=400', true,
  '{"options": [
    {"name": "Quantity / 份量", "type": "select", "choices": ["6 pieces / 6个", "10 pieces (+$4) / 10个"]}
  ]}'::jsonb),

('Chive Box - Large / 韭菜盒子（大）', 'Sides', 6.00, 'https://images.unsplash.com/photo-1496116218417-1a781b1c416c?w=400', true, '{}'),

('Chive Box - Small / 韭菜盒子（小）', 'Sides', 4.00, 'https://images.unsplash.com/photo-1496116218417-1a781b1c416c?w=400', true, '{}'),

('Meat Box / 肉盒', 'Sides', 6.00, 'https://images.unsplash.com/photo-1563245372-f21724e3856d?w=400', true, '{}'),

('Wood Ear Salad / 凉拌木耳', 'Sides', 5.00, 'https://images.unsplash.com/photo-1572695157366-5e585ab2b69f?w=400', true, '{}'),

-- Drinks (饮料)
('Coke / 可乐', 'Drinks', 3.00, 'https://images.unsplash.com/photo-1554866585-cd94860890b7?w=400', true,
  '{"options": [
    {"name": "Size / 大小", "type": "select", "choices": ["Regular / 普通", "Large (+$1) / 大杯"]}
  ]}'::jsonb),

('Sprite / 雪碧', 'Drinks', 3.00, 'https://images.unsplash.com/photo-1625772452859-1c03d5bf1137?w=400', true,
  '{"options": [
    {"name": "Size / 大小", "type": "select", "choices": ["Regular / 普通", "Large (+$1) / 大杯"]}
  ]}'::jsonb),

('Orange Juice / 橙汁', 'Drinks', 4.00, 'https://images.unsplash.com/photo-1600271886742-f049cd451bba?w=400', true, '{}'),

('Water / 矿泉水', 'Drinks', 2.00, 'https://images.unsplash.com/photo-1548839140-29a749e1cf4d?w=400', true, '{}');

-- 完成！
SELECT '菜单更新完成！' as status, COUNT(*) as total_items FROM menu;
