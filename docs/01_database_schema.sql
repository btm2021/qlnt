-- =====================================================
-- FURNITURE STORE MANAGEMENT SYSTEM - DATABASE SCHEMA
-- Tech: Supabase PostgreSQL
-- Version: 1.0
-- =====================================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =====================================================
-- 1. BRANCHES - Chi nhánh
-- =====================================================
CREATE TABLE branches (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  code VARCHAR(10) UNIQUE NOT NULL,        -- 'CN1', 'CN2', 'KHO_TONG'
  name VARCHAR(100) NOT NULL,
  address TEXT,
  phone VARCHAR(20),
  type VARCHAR(20) CHECK (type IN ('showroom', 'warehouse', 'both')) DEFAULT 'both',
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- =====================================================
-- 2. CATEGORIES - Danh mục sản phẩm
-- =====================================================
CREATE TABLE categories (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name VARCHAR(100) NOT NULL,
  parent_id UUID REFERENCES categories(id) ON DELETE SET NULL,
  slug VARCHAR(100) UNIQUE,
  icon VARCHAR(50),
  sort_order INT DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =====================================================
-- 3. PRODUCTS - Sản phẩm
-- =====================================================
CREATE TABLE products (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  sku VARCHAR(50) UNIQUE NOT NULL,         -- 'SOFA-DA-001'
  name VARCHAR(200) NOT NULL,
  category_id UUID REFERENCES categories(id) ON DELETE SET NULL,
  description TEXT,
  price_in DECIMAL(15,2),                  -- Giá nhập (ẩn với Sales)
  price_out DECIMAL(15,2) NOT NULL,        -- Giá bán
  min_stock INT DEFAULT 2,                 -- Cảnh báo hết hàng
  dimensions JSONB,                        -- {length, width, height, weight}
  images TEXT[],                           -- Array URLs
  warranty_months INT DEFAULT 12,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- =====================================================
-- 4. SUPPLIERS - Nhà cung cấp
-- =====================================================
CREATE TABLE suppliers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  code VARCHAR(20) UNIQUE NOT NULL,
  name VARCHAR(200) NOT NULL,
  contact_name VARCHAR(100),
  phone VARCHAR(20),
  email VARCHAR(100),
  address TEXT,
  tax_id VARCHAR(20),
  bank_account JSONB,                      -- {bank, account_no, holder}
  payment_terms INT DEFAULT 30,            -- Số ngày công nợ
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- =====================================================
-- 5. EMPLOYEES - Nhân viên
-- =====================================================
CREATE TABLE employees (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  auth_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  code VARCHAR(20) UNIQUE NOT NULL,        -- 'NV001'
  name VARCHAR(100) NOT NULL,
  phone VARCHAR(20),
  email VARCHAR(100),
  role VARCHAR(30) CHECK (role IN ('admin', 'manager', 'accountant', 'sales', 'warehouse', 'shipper')) NOT NULL,
  branch_id UUID REFERENCES branches(id) ON DELETE SET NULL,
  salary_base DECIMAL(15,2) DEFAULT 0,
  commission_rate DECIMAL(5,2) DEFAULT 0,  -- % hoa hồng
  avatar_url TEXT,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- =====================================================
-- 6. CUSTOMERS - Khách hàng
-- =====================================================
CREATE TABLE customers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  phone VARCHAR(20) UNIQUE NOT NULL,       -- Key chính
  name VARCHAR(100),
  email VARCHAR(100),
  address TEXT,
  district VARCHAR(100),
  city VARCHAR(100),
  rank VARCHAR(20) DEFAULT 'bronze' CHECK (rank IN ('bronze', 'silver', 'gold', 'vip')),
  total_spent DECIMAL(15,2) DEFAULT 0,
  affiliate_balance DECIMAL(15,2) DEFAULT 0,
  referred_by UUID REFERENCES customers(id) ON DELETE SET NULL,
  birthday DATE,
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- =====================================================
-- 7. INVENTORY - Tồn kho
-- =====================================================
CREATE TABLE inventory (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  product_id UUID REFERENCES products(id) ON DELETE CASCADE NOT NULL,
  branch_id UUID REFERENCES branches(id) ON DELETE CASCADE NOT NULL,
  quantity INT DEFAULT 0,
  reserved INT DEFAULT 0,                  -- Đã đặt, chưa xuất
  location VARCHAR(20),                    -- 'WH1-A-02'
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(product_id, branch_id)
);

-- =====================================================
-- 8. STOCK_MOVEMENTS - Lịch sử biến động kho
-- =====================================================
CREATE TABLE stock_movements (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  product_id UUID REFERENCES products(id) ON DELETE CASCADE NOT NULL,
  branch_id UUID REFERENCES branches(id) ON DELETE CASCADE NOT NULL,
  type VARCHAR(20) CHECK (type IN ('in', 'out', 'transfer_in', 'transfer_out', 'adjust')) NOT NULL,
  quantity INT NOT NULL,                   -- Số lượng (+/-)
  reference_type VARCHAR(50),              -- 'order', 'po', 'transfer', 'cycle_count'
  reference_id UUID,                       -- ID đơn hàng/PO
  reason TEXT,
  created_by UUID REFERENCES employees(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =====================================================
-- 9. PURCHASE_ORDERS - Đơn đặt hàng NCC
-- =====================================================
CREATE TABLE purchase_orders (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  code VARCHAR(20) UNIQUE NOT NULL,        -- 'PO-2024-0001'
  supplier_id UUID REFERENCES suppliers(id) ON DELETE RESTRICT NOT NULL,
  branch_id UUID REFERENCES branches(id) ON DELETE RESTRICT NOT NULL,
  status VARCHAR(20) CHECK (status IN ('draft', 'sent', 'partial', 'completed', 'cancelled')) DEFAULT 'draft',
  expected_date DATE,
  total_amount DECIMAL(15,2) DEFAULT 0,
  notes TEXT,
  created_by UUID REFERENCES employees(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- =====================================================
-- 10. PO_ITEMS - Chi tiết đơn đặt hàng
-- =====================================================
CREATE TABLE po_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  po_id UUID REFERENCES purchase_orders(id) ON DELETE CASCADE NOT NULL,
  product_id UUID REFERENCES products(id) ON DELETE RESTRICT NOT NULL,
  quantity_ordered INT NOT NULL,
  quantity_received INT DEFAULT 0,
  unit_price DECIMAL(15,2) NOT NULL,
  notes TEXT
);

-- =====================================================
-- 11. ORDERS - Đơn hàng
-- =====================================================
CREATE TABLE orders (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  code VARCHAR(20) UNIQUE NOT NULL,        -- 'SO-2024-0001'
  customer_id UUID REFERENCES customers(id) ON DELETE RESTRICT NOT NULL,
  branch_id UUID REFERENCES branches(id) ON DELETE RESTRICT NOT NULL,
  sales_id UUID REFERENCES employees(id) ON DELETE SET NULL,
  referral_id UUID REFERENCES customers(id) ON DELETE SET NULL,
  
  -- Giá trị
  subtotal DECIMAL(15,2) DEFAULT 0,
  discount_amount DECIMAL(15,2) DEFAULT 0,
  coupon_code VARCHAR(50),
  shipping_fee DECIMAL(15,2) DEFAULT 0,
  total_amount DECIMAL(15,2) DEFAULT 0,
  
  -- Thanh toán
  deposit_amount DECIMAL(15,2) DEFAULT 0,
  paid_amount DECIMAL(15,2) DEFAULT 0,
  payment_status VARCHAR(20) CHECK (payment_status IN ('pending', 'partial', 'paid', 'refunded')) DEFAULT 'pending',
  
  -- Giao hàng
  delivery_address TEXT,
  delivery_date DATE,
  delivery_time VARCHAR(20),               -- '08:00-12:00'
  delivery_notes TEXT,                     -- 'Hẻm nhỏ, lên lầu 3'
  
  -- Trạng thái
  status VARCHAR(30) CHECK (status IN (
    'draft', 'pending_approval', 'approved', 
    'picking', 'packed', 'delivering', 
    'delivered', 'completed', 'cancelled', 'returned'
  )) DEFAULT 'draft',
  
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- =====================================================
-- 12. ORDER_ITEMS - Chi tiết đơn hàng
-- =====================================================
CREATE TABLE order_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_id UUID REFERENCES orders(id) ON DELETE CASCADE NOT NULL,
  product_id UUID REFERENCES products(id) ON DELETE RESTRICT NOT NULL,
  quantity INT NOT NULL,
  unit_price DECIMAL(15,2) NOT NULL,
  discount DECIMAL(15,2) DEFAULT 0,
  total DECIMAL(15,2) NOT NULL,
  warehouse_id UUID REFERENCES branches(id) ON DELETE SET NULL,
  notes TEXT
);

-- =====================================================
-- 13. PAYMENTS - Thanh toán
-- =====================================================
CREATE TABLE payments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_id UUID REFERENCES orders(id) ON DELETE CASCADE,
  type VARCHAR(20) CHECK (type IN ('deposit', 'full', 'cod', 'refund')) NOT NULL,
  method VARCHAR(20) CHECK (method IN ('cash', 'transfer', 'card', 'momo', 'vnpay')) NOT NULL,
  amount DECIMAL(15,2) NOT NULL,
  reference VARCHAR(100),                  -- Mã giao dịch
  notes TEXT,
  received_by UUID REFERENCES employees(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =====================================================
-- 14. DELIVERY_LOGS - Lịch sử giao hàng
-- =====================================================
CREATE TABLE delivery_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_id UUID REFERENCES orders(id) ON DELETE CASCADE NOT NULL,
  shipper_id UUID REFERENCES employees(id) ON DELETE SET NULL,
  status VARCHAR(30) CHECK (status IN (
    'assigned', 'picked_up', 'in_transit', 
    'arrived', 'installing', 'completed', 'failed'
  )) NOT NULL,
  location_lat DECIMAL(10, 8),
  location_lng DECIMAL(11, 8),
  photo_before TEXT[],                     -- Ảnh trước khi giao
  photo_after TEXT[],                      -- Ảnh sau lắp đặt
  signature_url TEXT,                      -- Chữ ký khách
  cod_collected DECIMAL(15,2) DEFAULT 0,
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =====================================================
-- 15. TASKS - Công việc hàng ngày
-- =====================================================
CREATE TABLE tasks (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  title VARCHAR(200) NOT NULL,
  description TEXT,
  type VARCHAR(30),                        -- 'cycle_count', 'follow_up', 'cleaning'
  assigned_to UUID REFERENCES employees(id) ON DELETE SET NULL,
  branch_id UUID REFERENCES branches(id) ON DELETE SET NULL,
  due_date DATE,
  priority VARCHAR(10) CHECK (priority IN ('low', 'medium', 'high')) DEFAULT 'medium',
  status VARCHAR(20) CHECK (status IN ('pending', 'in_progress', 'completed', 'cancelled')) DEFAULT 'pending',
  completed_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =====================================================
-- 16. WARRANTY_TICKETS - Phiếu bảo hành
-- =====================================================
CREATE TABLE warranty_tickets (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  code VARCHAR(20) UNIQUE NOT NULL,        -- 'WR-2024-0001'
  order_id UUID REFERENCES orders(id) ON DELETE SET NULL,
  customer_id UUID REFERENCES customers(id) ON DELETE RESTRICT NOT NULL,
  product_id UUID REFERENCES products(id) ON DELETE RESTRICT NOT NULL,
  type VARCHAR(20) CHECK (type IN ('warranty', 'repair', 'return')) NOT NULL,
  description TEXT,
  photos TEXT[],
  status VARCHAR(20) CHECK (status IN ('new', 'assigned', 'in_progress', 'resolved', 'closed')) DEFAULT 'new',
  assigned_to UUID REFERENCES employees(id) ON DELETE SET NULL,
  resolution TEXT,
  cost DECIMAL(15,2) DEFAULT 0,            -- Chi phí sửa chữa
  created_at TIMESTAMPTZ DEFAULT NOW(),
  resolved_at TIMESTAMPTZ
);

-- =====================================================
-- 17. AFFILIATE_TRANSACTIONS - Giao dịch Affiliate
-- =====================================================
CREATE TABLE affiliate_transactions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  beneficiary_id UUID REFERENCES customers(id) ON DELETE RESTRICT NOT NULL,
  source_order_id UUID REFERENCES orders(id) ON DELETE SET NULL,
  type VARCHAR(20) CHECK (type IN ('commission', 'withdrawal', 'used')) NOT NULL,
  amount DECIMAL(15,2) NOT NULL,
  balance_after DECIMAL(15,2),
  status VARCHAR(20) CHECK (status IN ('pending', 'approved', 'paid', 'cancelled')) DEFAULT 'pending',
  notes TEXT,
  approved_by UUID REFERENCES employees(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =====================================================
-- 18. PRICE_HISTORY - Lịch sử thay đổi giá
-- =====================================================
CREATE TABLE price_history (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  product_id UUID REFERENCES products(id) ON DELETE CASCADE NOT NULL,
  old_price DECIMAL(15,2),
  new_price DECIMAL(15,2) NOT NULL,
  changed_by UUID REFERENCES employees(id) ON DELETE SET NULL,
  reason TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =====================================================
-- 19. SETTINGS - Cấu hình hệ thống
-- =====================================================
CREATE TABLE settings (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  key VARCHAR(100) UNIQUE NOT NULL,
  value JSONB NOT NULL,
  description TEXT,
  updated_by UUID REFERENCES employees(id) ON DELETE SET NULL,
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- =====================================================
-- INDEXES
-- =====================================================

-- Products
CREATE INDEX idx_products_sku ON products(sku);
CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_products_active ON products(is_active);

-- Inventory
CREATE INDEX idx_inventory_product ON inventory(product_id);
CREATE INDEX idx_inventory_branch ON inventory(branch_id);
CREATE INDEX idx_inventory_low_stock ON inventory(quantity) WHERE quantity < 5;

-- Orders
CREATE INDEX idx_orders_customer ON orders(customer_id);
CREATE INDEX idx_orders_branch ON orders(branch_id);
CREATE INDEX idx_orders_sales ON orders(sales_id);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_orders_date ON orders(created_at);
CREATE INDEX idx_orders_delivery_date ON orders(delivery_date);

-- Customers
CREATE INDEX idx_customers_phone ON customers(phone);
CREATE INDEX idx_customers_referrer ON customers(referred_by);

-- Stock Movements
CREATE INDEX idx_stock_movements_product ON stock_movements(product_id);
CREATE INDEX idx_stock_movements_date ON stock_movements(created_at);

-- Delivery Logs
CREATE INDEX idx_delivery_logs_order ON delivery_logs(order_id);
CREATE INDEX idx_delivery_logs_shipper ON delivery_logs(shipper_id);
CREATE INDEX idx_delivery_logs_date ON delivery_logs(created_at);

-- =====================================================
-- TRIGGERS
-- =====================================================

-- Auto update updated_at
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_products_updated_at
  BEFORE UPDATE ON products
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trigger_orders_updated_at
  BEFORE UPDATE ON orders
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trigger_customers_updated_at
  BEFORE UPDATE ON customers
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trigger_employees_updated_at
  BEFORE UPDATE ON employees
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trigger_inventory_updated_at
  BEFORE UPDATE ON inventory
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- Log price changes
CREATE OR REPLACE FUNCTION log_price_change()
RETURNS TRIGGER AS $$
BEGIN
  IF OLD.price_out IS DISTINCT FROM NEW.price_out THEN
    INSERT INTO price_history (product_id, old_price, new_price)
    VALUES (NEW.id, OLD.price_out, NEW.price_out);
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_products_price_change
  AFTER UPDATE ON products
  FOR EACH ROW EXECUTE FUNCTION log_price_change();

-- =====================================================
-- FUNCTIONS
-- =====================================================

-- Generate order code
CREATE OR REPLACE FUNCTION generate_order_code()
RETURNS TEXT AS $$
DECLARE
  year_prefix TEXT;
  next_num INT;
BEGIN
  year_prefix := 'SO-' || TO_CHAR(NOW(), 'YYYY') || '-';
  SELECT COALESCE(MAX(CAST(SUBSTRING(code FROM year_prefix || '(\d+)') AS INT)), 0) + 1
  INTO next_num
  FROM orders
  WHERE code LIKE year_prefix || '%';
  RETURN year_prefix || LPAD(next_num::TEXT, 4, '0');
END;
$$ LANGUAGE plpgsql;

-- Generate PO code
CREATE OR REPLACE FUNCTION generate_po_code()
RETURNS TEXT AS $$
DECLARE
  year_prefix TEXT;
  next_num INT;
BEGIN
  year_prefix := 'PO-' || TO_CHAR(NOW(), 'YYYY') || '-';
  SELECT COALESCE(MAX(CAST(SUBSTRING(code FROM year_prefix || '(\d+)') AS INT)), 0) + 1
  INTO next_num
  FROM purchase_orders
  WHERE code LIKE year_prefix || '%';
  RETURN year_prefix || LPAD(next_num::TEXT, 4, '0');
END;
$$ LANGUAGE plpgsql;

-- Calculate affiliate commission
CREATE OR REPLACE FUNCTION calculate_affiliate_commission(
  p_order_id UUID,
  p_commission_rate DECIMAL DEFAULT 0.05
)
RETURNS VOID AS $$
DECLARE
  v_order RECORD;
  v_commission DECIMAL;
BEGIN
  SELECT * INTO v_order FROM orders WHERE id = p_order_id;
  
  IF v_order.referral_id IS NOT NULL THEN
    v_commission := v_order.total_amount * p_commission_rate;
    
    INSERT INTO affiliate_transactions (
      beneficiary_id, source_order_id, type, amount, status
    ) VALUES (
      v_order.referral_id, p_order_id, 'commission', v_commission, 'pending'
    );
  END IF;
END;
$$ LANGUAGE plpgsql;

-- Update inventory on order completion
CREATE OR REPLACE FUNCTION update_inventory_on_order_complete()
RETURNS TRIGGER AS $$
DECLARE
  item RECORD;
BEGIN
  IF NEW.status = 'completed' AND OLD.status != 'completed' THEN
    -- Deduct inventory
    FOR item IN SELECT * FROM order_items WHERE order_id = NEW.id
    LOOP
      UPDATE inventory
      SET quantity = quantity - item.quantity,
          reserved = reserved - item.quantity
      WHERE product_id = item.product_id
        AND branch_id = COALESCE(item.warehouse_id, NEW.branch_id);
      
      -- Log stock movement
      INSERT INTO stock_movements (
        product_id, branch_id, type, quantity, reference_type, reference_id
      ) VALUES (
        item.product_id,
        COALESCE(item.warehouse_id, NEW.branch_id),
        'out',
        -item.quantity,
        'order',
        NEW.id
      );
    END LOOP;
    
    -- Update customer total spent
    UPDATE customers
    SET total_spent = total_spent + NEW.total_amount
    WHERE id = NEW.customer_id;
    
    -- Calculate affiliate commission
    PERFORM calculate_affiliate_commission(NEW.id);
  END IF;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_order_complete
  AFTER UPDATE ON orders
  FOR EACH ROW EXECUTE FUNCTION update_inventory_on_order_complete();
