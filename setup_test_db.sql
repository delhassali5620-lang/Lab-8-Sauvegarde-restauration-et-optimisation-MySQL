CREATE DATABASE IF NOT EXISTS shop_db;
USE shop_db;

CREATE TABLE customers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    total DECIMAL(10, 2) NOT NULL,
    status ENUM('pending', 'shipped', 'delivered') DEFAULT 'pending',
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(id)
);

-- Insertion de données de test
INSERT INTO customers (name, email) VALUES
('Alice Martin', 'alice@example.com'),
('Bob Smith', 'bob@example.com'),
('Charlie Brown', 'charlie@example.com');

INSERT INTO orders (customer_id, total, status) VALUES
(1, 150.50, 'delivered'),
(2, 200.00, 'shipped'),
(3, 75.25, 'pending');

--etape 4
mysqldump [options] [base_de_données] [tables]
mysqldump -u root -p shop_db > backup_shop_db.sql
ls -lh backup_shop_db.sql
mysqldump -u root -p --single-transaction --routines --triggers --add-drop-table shop_db > backup_shop_db_optimized.sql

--etape 5

mysqldump -u root -p shop_db customers > backup_customers_only.sql
mysqldump -u root -p --databases shop_db analytics_db > backup_multiple_dbs.sql
mysqldump -u root -p shop_db | gzip > backup_shop_db.sql.gz
gunzip -c backup_shop_db.sql.gz | mysql -u root -p
mysqldump -u root -p --ignore-table=shop_db.temp_logs shop_db > backup_no_logs.sql

--etape 6

-- Option 1 : Supprimer la base (DANGEREUX)
DROP DATABASE IF EXISTS shop_db;

-- Option 2 : Renommer la base (Recommandé pour les tests)
RENAME DATABASE shop_db TO shop_db_old;
mysql -u root -p < backup_shop_db.sql
gunzip -c backup_shop_db.sql.gz | mysql -u root -p
USE shop_db;
SELECT COUNT(*) FROM customers;
SELECT * FROM orders LIMIT 5;

--etape 7
#!/bin/bash

# Variables de configuration
DB_USER="root"
DB_PASS="votre_mot_de_passe"
DB_NAME="shop_db"
BACKUP_DIR="/var/backups/mysql"
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="${BACKUP_DIR}/${DB_NAME}_${DATE}.sql.gz"

# Création du répertoire de sauvegarde s'il n'existe pas
mkdir -p ${BACKUP_DIR}

# Exécution de la sauvegarde compressée
mysqldump -u ${DB_USER} -p${DB_PASS} --single-transaction ${DB_NAME} | gzip > ${BACKUP_FILE}

# Vérification du statut de la commande
if [ $? -eq 0 ]; then
    echo "Sauvegarde réussie : ${BACKUP_FILE}"
    # Optionnel : Supprimer les sauvegardes de plus de 7 jours
    find ${BACKUP_DIR} -name "${DB_NAME}_*.sql.gz" -mtime +7 -delete
else
    echo "Échec de la sauvegarde" >&2
    exit 1
fi
chmod +x backup_mysql.sh
0 2 * * * /chemin/vers/backup_mysql.sh >> /var/log/mysql_backup.log 2>&1

Bonnes pratiques de sécurité

--etape 8

EXPLAIN SELECT * FROM orders WHERE customer_id = 1;

--etape 9
-- Vérifier les index existants
SHOW INDEX FROM orders;

-- Créer un index sur customer_id
CREATE INDEX idx_orders_customer_id ON orders(customer_id);
EXPLAIN SELECT * FROM orders WHERE customer_id = 1;
CREATE INDEX idx_orders_customer_status ON orders(customer_id, status);

--etape 10
SELECT customer_id, SUM(total) as total_spent
FROM orders
WHERE status = 'delivered'
GROUP BY customer_id
ORDER BY total_spent DESC;
CREATE INDEX idx_orders_status_customer ON orders(status, customer_id, total);

--etape 11

-- Activer le log des requêtes lentes
SET GLOBAL slow_query_log = 'ON';

-- Définir le seuil de temps (en secondes)
SET GLOBAL long_query_time = 1;

-- Spécifier le fichier de log
SET GLOBAL slow_query_log_file = '/var/log/mysql/slow.log';

# Time: 2023-10-27T14:30:00.000000Z
# User@Host: root[root] @ localhost []
# Query_time: 2.500000  Lock_time: 0.000100 Rows_sent: 100  Rows_examined: 100000
SET timestamp=1698390600;
SELECT * FROM orders WHERE total > 100 ORDER BY order_date DESC;
CREATE INDEX idx_orders_total_date ON orders(total, order_date);

--etape 12
-- Ajout d'une colonne dénormalisée
ALTER TABLE orders ADD COLUMN customer_name VARCHAR(100);

-- Mise à jour des valeurs
UPDATE orders o
JOIN customers c ON o.customer_id = c.id
SET o.customer_name = c.name;
