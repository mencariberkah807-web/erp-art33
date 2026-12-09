-- ARTKRILIK ERP V3 workflow role permission matrix.
-- Keep Owner full access and preserve Finance payment access from migration 025.
-- Operational permissions are granted only to the role responsible for each action.

INSERT INTO permissions (code, name)
VALUES ('DASHBOARD_VIEW', 'Dashboard - View')
ON CONFLICT (code) DO NOTHING;

-- CS Admin: master data, sales order lifecycle, read-only operational visibility,
-- handover, and payment visibility. Finance remains responsible for recording payments.
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r
JOIN permissions p ON p.code IN (
  'DASHBOARD_VIEW',
  'CUSTOMER_VIEW', 'CUSTOMER_CREATE', 'CUSTOMER_EDIT',
  'PRODUCT_VIEW', 'PRODUCT_CREATE', 'PRODUCT_EDIT',
  'SALES_ORDER_VIEW', 'SALES_ORDER_CREATE', 'SALES_ORDER_EDIT', 'SALES_ORDER_ACTION',
  'WORK_ORDER_VIEW', 'PRODUCTION_VIEW', 'PACKING_VIEW',
  'HANDOVER_VIEW', 'HANDOVER_ACTION',
  'PAYMENT_VIEW'
)
WHERE r.code = 'CS_ADMIN'
ON CONFLICT DO NOTHING;

-- Finance: dashboard, customer/product read access, sales order read access,
-- and payment access. PAYMENT_VIEW / PAYMENT_CREATE are also explicitly
-- maintained by migration 025 and intentionally remain unchanged here.
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r
JOIN permissions p ON p.code IN (
  'DASHBOARD_VIEW',
  'CUSTOMER_VIEW', 'PRODUCT_VIEW',
  'SALES_ORDER_VIEW',
  'PAYMENT_VIEW', 'PAYMENT_CREATE'
)
WHERE r.code = 'FINANCE'
ON CONFLICT DO NOTHING;

-- Operator: production execution and Work Order lifecycle only.
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r
JOIN permissions p ON p.code IN (
  'DASHBOARD_VIEW',
  'CUSTOMER_VIEW', 'PRODUCT_VIEW',
  'SALES_ORDER_VIEW',
  'WORK_ORDER_VIEW', 'WORK_ORDER_ACTION',
  'PRODUCTION_VIEW', 'PRODUCTION_ACTION'
)
WHERE r.code = 'OPERATOR'
ON CONFLICT DO NOTHING;

-- Pack: view order context and execute packing / RTS preparation.
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r
JOIN permissions p ON p.code IN (
  'DASHBOARD_VIEW',
  'SALES_ORDER_VIEW',
  'PACKING_VIEW', 'PACKING_ACTION'
)
WHERE r.code = 'PACK'
ON CONFLICT DO NOTHING;
