package demo

import kotlinx.serialization.json.Json
import org.apache.kafka.clients.producer.ProducerRecord
import java.util.UUID

private val customers = listOf("alice", "bob", "carol", "dave", "erin", "frank")
private val items = listOf("keyboard", "mouse", "monitor")

fun main(args: Array<String>) {
    when (args.firstOrNull()) {
        "setup" -> {
            createTopics()
            Inventory.connect().use { it.reset(mapOf("keyboard" to 10, "mouse" to 10, "monitor" to 5)) }
            println("stock loaded")
        }
        "produce" -> produce(args.getOrNull(1)?.toInt() ?: 10)
        "poison" -> send("mallory", "this is not an order")
        "inventory" -> inventory()
        "notifications" -> notifications()
        else -> println("usage: setup | produce [count] | poison | inventory | notifications")
    }
}

private fun produce(count: Int) = newProducer().use { producer ->
    repeat(count) { i ->
        val order = Order(
            orderId = UUID.randomUUID().toString().take(8),
            customerId = customers[i % customers.size],
            item = items[i % items.size],
            quantity = 1 + i % 3,
        )
        // The customer id is the key, so one customer's orders stay in one partition, in order.
        val meta = producer.send(ProducerRecord(ORDERS, order.customerId, Json.encodeToString(order))).get()
        println("sent ${order.orderId} ${order.customerId.padEnd(6)} ${order.quantity}x ${order.item.padEnd(8)} -> p${meta.partition()}@${meta.offset()}")
    }
}

private fun send(key: String, value: String) = newProducer().use { producer ->
    val meta = producer.send(ProducerRecord(ORDERS, key, value)).get()
    println("sent raw record -> p${meta.partition()}@${meta.offset()}")
}

private fun inventory() {
    Inventory.connect().use { inventory ->
        consume("inventory") { record ->
            val order = Json.decodeFromString<Order>(record.value())
            val result = when (val outcome = inventory.reserve(order)) {
                is Outcome.Reserved -> "reserved, ${outcome.remaining} left"
                is Outcome.OutOfStock -> "REJECTED, only ${outcome.available} left"
                Outcome.Duplicate -> "duplicate, ignored"
            }
            println("[inventory] p${record.partition()}@${record.offset()} ${order.quantity}x ${order.item}: $result")
        }
    }
}

private fun notifications() = consume("notifications") { record ->
    val order = Json.decodeFromString<Order>(record.value())
    println("[notifications] p${record.partition()}@${record.offset()} email ${order.customerId}: order ${order.orderId} received")
}
