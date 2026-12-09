-- Restore the Finance role's granular access after legacy *_MANAGE cleanup.
-- Finance may review sales orders and manage payment records only.

INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r
JOIN permissions p
  ON p.code IN ('SALES_ORDER_VIEW', 'PAYMENT_VIEW', 'PAYMENT_CREATE')
WHERE r.code = 'FINANCE'
ON CONFLICT DO NOTHING;
