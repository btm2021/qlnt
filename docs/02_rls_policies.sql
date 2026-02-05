-- =====================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- Supabase PostgreSQL
-- =====================================================

-- Enable RLS on all tables
ALTER TABLE branches ENABLE ROW LEVEL SECURITY;
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE suppliers ENABLE ROW LEVEL SECURITY;
ALTER TABLE employees ENABLE ROW LEVEL SECURITY;
ALTER TABLE customers ENABLE ROW LEVEL SECURITY;
ALTER TABLE inventory ENABLE ROW LEVEL SECURITY;
ALTER TABLE stock_movements ENABLE ROW LEVEL SECURITY;
ALTER TABLE purchase_orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE po_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE delivery_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE warranty_tickets ENABLE ROW LEVEL SECURITY;
ALTER TABLE affiliate_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE price_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE settings ENABLE ROW LEVEL SECURITY;

-- =====================================================
-- HELPER FUNCTIONS
-- =====================================================

-- Get current employee
CREATE OR REPLACE FUNCTION get_current_employee()
RETURNS employees AS $$
  SELECT * FROM employees WHERE auth_id = auth.uid() LIMIT 1;
$$ LANGUAGE sql SECURITY DEFINER;

-- Get current employee role
CREATE OR REPLACE FUNCTION get_current_role()
RETURNS TEXT AS $$
  SELECT role FROM employees WHERE auth_id = auth.uid() LIMIT 1;
$$ LANGUAGE sql SECURITY DEFINER;

-- Get current branch_id
CREATE OR REPLACE FUNCTION get_current_branch_id()
RETURNS UUID AS $$
  SELECT branch_id FROM employees WHERE auth_id = auth.uid() LIMIT 1;
$$ LANGUAGE sql SECURITY DEFINER;

-- Check if user is admin
CREATE OR REPLACE FUNCTION is_admin()
RETURNS BOOLEAN AS $$
  SELECT EXISTS (
    SELECT 1 FROM employees 
    WHERE auth_id = auth.uid() AND role = 'admin'
  );
$$ LANGUAGE sql SECURITY DEFINER;

-- Check if user is manager or admin
CREATE OR REPLACE FUNCTION is_manager_or_admin()
RETURNS BOOLEAN AS $$
  SELECT EXISTS (
    SELECT 1 FROM employees 
    WHERE auth_id = auth.uid() AND role IN ('admin', 'manager')
  );
$$ LANGUAGE sql SECURITY DEFINER;

-- =====================================================
-- BRANCHES POLICIES
-- =====================================================
CREATE POLICY "branches_select_all" ON branches
  FOR SELECT USING (true);

CREATE POLICY "branches_admin_manage" ON branches
  FOR ALL USING (is_admin());

-- =====================================================
-- CATEGORIES POLICIES
-- =====================================================
CREATE POLICY "categories_select_all" ON categories
  FOR SELECT USING (true);

CREATE POLICY "categories_admin_manage" ON categories
  FOR ALL USING (is_admin());

-- =====================================================
-- PRODUCTS POLICIES
-- =====================================================
-- Everyone can view products (price_in hidden at application level for sales/shipper)
CREATE POLICY "products_select_all" ON products
  FOR SELECT USING (true);

-- Only admin/manager/accountant can manage products
CREATE POLICY "products_manage" ON products
  FOR ALL USING (
    get_current_role() IN ('admin', 'manager', 'accountant')
  );

-- =====================================================
-- SUPPLIERS POLICIES
-- =====================================================
CREATE POLICY "suppliers_select" ON suppliers
  FOR SELECT USING (
    get_current_role() IN ('admin', 'manager', 'accountant', 'warehouse')
  );

CREATE POLICY "suppliers_manage" ON suppliers
  FOR ALL USING (
    get_current_role() IN ('admin', 'accountant')
  );

-- =====================================================
-- EMPLOYEES POLICIES
-- =====================================================
-- Admin sees all, others see only themselves and same branch
CREATE POLICY "employees_select" ON employees
  FOR SELECT USING (
    CASE
      WHEN get_current_role() = 'admin' THEN true
      WHEN get_current_role() = 'manager' THEN branch_id = get_current_branch_id()
      ELSE auth_id = auth.uid()
    END
  );

CREATE POLICY "employees_admin_manage" ON employees
  FOR ALL USING (is_admin());

-- =====================================================
-- CUSTOMERS POLICIES
-- =====================================================
-- Admin/Manager see all, Sales see only their customers
CREATE POLICY "customers_select" ON customers
  FOR SELECT USING (
    CASE
      WHEN get_current_role() IN ('admin', 'manager', 'accountant') THEN true
      WHEN get_current_role() = 'sales' THEN
        id IN (SELECT customer_id FROM orders WHERE sales_id = (SELECT id FROM employees WHERE auth_id = auth.uid()))
      ELSE false
    END
  );

CREATE POLICY "customers_insert" ON customers
  FOR INSERT WITH CHECK (
    get_current_role() IN ('admin', 'manager', 'sales')
  );

CREATE POLICY "customers_update" ON customers
  FOR UPDATE USING (
    get_current_role() IN ('admin', 'manager', 'sales')
  );

-- =====================================================
-- INVENTORY POLICIES
-- =====================================================
CREATE POLICY "inventory_select" ON inventory
  FOR SELECT USING (
    get_current_role() IS NOT NULL
  );

CREATE POLICY "inventory_manage" ON inventory
  FOR ALL USING (
    get_current_role() IN ('admin', 'manager', 'accountant', 'warehouse')
  );

-- =====================================================
-- STOCK_MOVEMENTS POLICIES
-- =====================================================
CREATE POLICY "stock_movements_select" ON stock_movements
  FOR SELECT USING (
    get_current_role() IN ('admin', 'manager', 'accountant', 'warehouse')
  );

CREATE POLICY "stock_movements_insert" ON stock_movements
  FOR INSERT WITH CHECK (
    get_current_role() IN ('admin', 'manager', 'accountant', 'warehouse')
  );

-- =====================================================
-- PURCHASE_ORDERS POLICIES
-- =====================================================
CREATE POLICY "po_select" ON purchase_orders
  FOR SELECT USING (
    get_current_role() IN ('admin', 'manager', 'accountant', 'warehouse')
  );

CREATE POLICY "po_manage" ON purchase_orders
  FOR ALL USING (
    get_current_role() IN ('admin', 'accountant')
  );

-- =====================================================
-- PO_ITEMS POLICIES
-- =====================================================
CREATE POLICY "po_items_select" ON po_items
  FOR SELECT USING (
    get_current_role() IN ('admin', 'manager', 'accountant', 'warehouse')
  );

CREATE POLICY "po_items_manage" ON po_items
  FOR ALL USING (
    get_current_role() IN ('admin', 'accountant')
  );

-- =====================================================
-- ORDERS POLICIES
-- =====================================================
-- Admin/Manager see all, Sales see only their orders
CREATE POLICY "orders_select" ON orders
  FOR SELECT USING (
    CASE
      WHEN get_current_role() IN ('admin', 'manager', 'accountant') THEN true
      WHEN get_current_role() = 'warehouse' THEN 
        status IN ('approved', 'picking', 'packed')
      WHEN get_current_role() = 'shipper' THEN
        id IN (SELECT order_id FROM delivery_logs WHERE shipper_id = (SELECT id FROM employees WHERE auth_id = auth.uid()))
        OR status IN ('packed', 'delivering')
      WHEN get_current_role() = 'sales' THEN
        sales_id = (SELECT id FROM employees WHERE auth_id = auth.uid())
      ELSE false
    END
  );

CREATE POLICY "orders_insert" ON orders
  FOR INSERT WITH CHECK (
    get_current_role() IN ('admin', 'manager', 'sales')
  );

CREATE POLICY "orders_update" ON orders
  FOR UPDATE USING (
    CASE
      WHEN get_current_role() IN ('admin', 'manager', 'accountant') THEN true
      WHEN get_current_role() = 'warehouse' THEN 
        status IN ('approved', 'picking', 'packed')
      WHEN get_current_role() = 'shipper' THEN
        id IN (SELECT order_id FROM delivery_logs WHERE shipper_id = (SELECT id FROM employees WHERE auth_id = auth.uid()))
      WHEN get_current_role() = 'sales' THEN
        sales_id = (SELECT id FROM employees WHERE auth_id = auth.uid())
        AND status IN ('draft', 'pending_approval')
      ELSE false
    END
  );

-- =====================================================
-- ORDER_ITEMS POLICIES
-- =====================================================
CREATE POLICY "order_items_select" ON order_items
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM orders 
      WHERE orders.id = order_items.order_id
    )
  );

CREATE POLICY "order_items_manage" ON order_items
  FOR ALL USING (
    get_current_role() IN ('admin', 'manager', 'sales')
  );

-- =====================================================
-- PAYMENTS POLICIES
-- =====================================================
CREATE POLICY "payments_select" ON payments
  FOR SELECT USING (
    get_current_role() IN ('admin', 'manager', 'accountant', 'sales')
  );

CREATE POLICY "payments_manage" ON payments
  FOR ALL USING (
    get_current_role() IN ('admin', 'accountant')
  );

-- =====================================================
-- DELIVERY_LOGS POLICIES
-- =====================================================
CREATE POLICY "delivery_logs_select" ON delivery_logs
  FOR SELECT USING (
    CASE
      WHEN get_current_role() IN ('admin', 'manager', 'accountant') THEN true
      WHEN get_current_role() = 'shipper' THEN
        shipper_id = (SELECT id FROM employees WHERE auth_id = auth.uid())
      ELSE false
    END
  );

CREATE POLICY "delivery_logs_insert" ON delivery_logs
  FOR INSERT WITH CHECK (
    get_current_role() IN ('admin', 'manager', 'shipper')
  );

CREATE POLICY "delivery_logs_update" ON delivery_logs
  FOR UPDATE USING (
    get_current_role() IN ('admin', 'manager')
    OR shipper_id = (SELECT id FROM employees WHERE auth_id = auth.uid())
  );

-- =====================================================
-- TASKS POLICIES
-- =====================================================
CREATE POLICY "tasks_select" ON tasks
  FOR SELECT USING (
    CASE
      WHEN get_current_role() IN ('admin', 'manager') THEN true
      ELSE assigned_to = (SELECT id FROM employees WHERE auth_id = auth.uid())
    END
  );

CREATE POLICY "tasks_manage" ON tasks
  FOR ALL USING (
    get_current_role() IN ('admin', 'manager')
  );

CREATE POLICY "tasks_update_own" ON tasks
  FOR UPDATE USING (
    assigned_to = (SELECT id FROM employees WHERE auth_id = auth.uid())
  );

-- =====================================================
-- WARRANTY_TICKETS POLICIES
-- =====================================================
CREATE POLICY "warranty_select" ON warranty_tickets
  FOR SELECT USING (
    CASE
      WHEN get_current_role() IN ('admin', 'manager', 'accountant') THEN true
      WHEN get_current_role() = 'shipper' THEN
        assigned_to = (SELECT id FROM employees WHERE auth_id = auth.uid())
      WHEN get_current_role() = 'sales' THEN
        customer_id IN (SELECT customer_id FROM orders WHERE sales_id = (SELECT id FROM employees WHERE auth_id = auth.uid()))
      ELSE false
    END
  );

CREATE POLICY "warranty_manage" ON warranty_tickets
  FOR ALL USING (
    get_current_role() IN ('admin', 'manager', 'sales')
  );

-- =====================================================
-- AFFILIATE_TRANSACTIONS POLICIES
-- =====================================================
CREATE POLICY "affiliate_select" ON affiliate_transactions
  FOR SELECT USING (
    get_current_role() IN ('admin', 'manager', 'accountant')
  );

CREATE POLICY "affiliate_manage" ON affiliate_transactions
  FOR ALL USING (
    get_current_role() IN ('admin', 'accountant')
  );

-- =====================================================
-- PRICE_HISTORY POLICIES
-- =====================================================
CREATE POLICY "price_history_select" ON price_history
  FOR SELECT USING (
    get_current_role() IN ('admin', 'manager', 'accountant')
  );

-- =====================================================
-- SETTINGS POLICIES
-- =====================================================
CREATE POLICY "settings_select" ON settings
  FOR SELECT USING (true);

CREATE POLICY "settings_manage" ON settings
  FOR ALL USING (is_admin());
