CREATE DATABASE IF NOT EXISTS auth_db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE DATABASE IF NOT EXISTS product_db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE DATABASE IF NOT EXISTS inventory_db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE DATABASE IF NOT EXISTS supplier_db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE DATABASE IF NOT EXISTS purchase_db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE DATABASE IF NOT EXISTS sales_db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE DATABASE IF NOT EXISTS notification_db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE DATABASE IF NOT EXISTS report_db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

GRANT ALL PRIVILEGES ON auth_db.* TO 'stockflow'@'%';
GRANT ALL PRIVILEGES ON product_db.* TO 'stockflow'@'%';
GRANT ALL PRIVILEGES ON inventory_db.* TO 'stockflow'@'%';
GRANT ALL PRIVILEGES ON supplier_db.* TO 'stockflow'@'%';
GRANT ALL PRIVILEGES ON purchase_db.* TO 'stockflow'@'%';
GRANT ALL PRIVILEGES ON sales_db.* TO 'stockflow'@'%';
GRANT ALL PRIVILEGES ON notification_db.* TO 'stockflow'@'%';
GRANT ALL PRIVILEGES ON report_db.* TO 'stockflow'@'%';
