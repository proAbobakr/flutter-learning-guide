package demo

import java.sql.Connection
import java.sql.DriverManager

/**
 * Stock and processed order ids live in Postgres, so every consumer instance
 * shares them and they survive restarts and rebalances.
 */
class Inventory(private val db: Connection) : AutoCloseable {
    init {
        db.createStatement().use {
            it.execute("CREATE TABLE IF NOT EXISTS stock (item text PRIMARY KEY, quantity int NOT NULL)")
            it.execute("CREATE TABLE IF NOT EXISTS processed (order_id text PRIMARY KEY)")
        }
        db.autoCommit = false
    }

    fun reserve(order: Order): Outcome {
        require(order.quantity > 0) { "quantity must be positive" }
        return transaction {
            // Kafka can redeliver a record, so the same order must not be applied twice.
            if (update("INSERT INTO processed VALUES (?) ON CONFLICT DO NOTHING", order.orderId) == 0) {
                Outcome.Duplicate
            } else {
                val reserved = update(
                    "UPDATE stock SET quantity = quantity - ? WHERE item = ? AND quantity >= ?",
                    order.quantity, order.item, order.quantity,
                )
                val left = quantityOf(order.item)
                if (reserved == 1) Outcome.Reserved(left) else Outcome.OutOfStock(left)
            }
        }
    }

    fun reset(stock: Map<String, Int>) = transaction {
        update("DELETE FROM processed")
        update("DELETE FROM stock")
        stock.forEach { (item, quantity) -> update("INSERT INTO stock VALUES (?, ?)", item, quantity) }
    }

    override fun close() = db.close()

    private fun <T> transaction(block: () -> T): T =
        try {
            block().also { db.commit() }
        } catch (e: Throwable) {
            db.rollback()
            throw e
        }

    private fun update(sql: String, vararg args: Any): Int =
        db.prepareStatement(sql).use { statement ->
            args.forEachIndexed { i, arg -> statement.setObject(i + 1, arg) }
            statement.executeUpdate()
        }

    private fun quantityOf(item: String): Int =
        db.prepareStatement("SELECT quantity FROM stock WHERE item = ?").use { statement ->
            statement.setString(1, item)
            statement.executeQuery().use { if (it.next()) it.getInt(1) else 0 }
        }

    companion object {
        fun connect(schema: String = "public"): Inventory {
            val url = System.getenv("DATABASE_URL") ?: "jdbc:postgresql://localhost:5432/postgres"
            val db = DriverManager.getConnection(url, "postgres", "demo")
            db.createStatement().use { it.execute("CREATE SCHEMA IF NOT EXISTS $schema") }
            db.schema = schema
            return Inventory(db)
        }
    }
}
