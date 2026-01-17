-- ===== УДАЛИТЬ СТАРЫЕ ТАБЛИЦЫ =====
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS user_configs CASCADE;
DROP TABLE IF EXISTS configs CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- ===== СОЗДАТЬ НОВЫЕ ТАБЛИЦЫ =====

-- 1. Товары для конструктора
CREATE TABLE products (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  price INTEGER NOT NULL,
  category TEXT NOT NULL CHECK (category IN ('cpu', 'gpu', 'ram', 'storage')),
  description TEXT,
  created_at TIMESTAMP DEFAULT NOW()
);

-- 2. Готовые сборки
CREATE TABLE configs (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  price INTEGER NOT NULL,
  category TEXT NOT NULL CHECK (category IN ('budget', 'gaming', 'streaming', 'premium')),
  specs TEXT[] NOT NULL,
  created_at TIMESTAMP DEFAULT NOW()
);

-- 3. Заказы
CREATE TABLE orders (
  id SERIAL PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id),
  user_name TEXT NOT NULL,
  user_phone TEXT NOT NULL,
  user_email TEXT NOT NULL,
  config_id INTEGER REFERENCES configs(id),
  config_name TEXT,
  total_price INTEGER NOT NULL,
  status TEXT DEFAULT 'new' CHECK (status IN ('new', 'processing', 'completed', 'cancelled')),
  comment TEXT,
  created_at TIMESTAMP DEFAULT NOW()
);

-- 4. Пользователи (расширенная)
CREATE TABLE users (
  id UUID REFERENCES auth.users PRIMARY KEY,
  email TEXT UNIQUE NOT NULL,
  full_name TEXT,
  role TEXT DEFAULT 'user' CHECK (role IN ('user', 'admin')),
  created_at TIMESTAMP DEFAULT NOW()
);

-- ===== ТЕСТОВЫЕ ДАННЫЕ =====

-- Товары
INSERT INTO products (name, price, category, description) VALUES
('Intel Core i5-13400F', 20000, 'cpu', '6P+4E ядер, 4.6 GHz'),
('AMD Ryzen 5 7600X', 22000, 'cpu', '6 ядер, 5.3 GHz'),
('NVIDIA RTX 4060 8GB', 30000, 'gpu', '8GB GDDR6'),
('AMD Radeon RX 7800 XT', 45000, 'gpu', '16GB GDDR6'),
('32GB DDR5 6000MHz', 12000, 'ram', '2x16GB'),
('2TB NVMe PCIe 4.0', 9000, 'storage', 'Чтение: 7000 MB/s');

-- Сборки
INSERT INTO configs (name, price, category, specs) VALUES
('VOSTOK MINIMAL', 75000, 'budget', ARRAY['Intel Core i5-13400F', 'NVIDIA RTX 4060 8GB', '16GB DDR4 3200MHz', '1TB NVMe SSD']),
('VOSTOK GAMING', 120000, 'gaming', ARRAY['AMD Ryzen 7 7800X3D', 'NVIDIA RTX 4070 Ti 12GB', '32GB DDR5 6000MHz', '2TB NVMe PCIe 4.0']),
('VOSTOK STREAM', 180000, 'streaming', ARRAY['Intel Core i7-13700K', 'NVIDIA RTX 4080 16GB', '64GB DDR5 6400MHz', '4TB NVMe + 8TB HDD']);

-- ===== RLS ПОЛИТИКИ =====
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view own orders" ON orders FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Admins can view all orders" ON orders FOR SELECT USING (EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin'));

ALTER TABLE users ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view own profile" ON users FOR SELECT USING (auth.uid() = id);