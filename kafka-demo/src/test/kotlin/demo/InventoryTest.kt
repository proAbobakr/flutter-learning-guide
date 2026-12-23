package demo

import kotlin.test.AfterTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith

/** Needs Postgres: docker compose up -d --wait */
class InventoryTest {
    private val inventory = Inventory.connect(schema = "test").apply { reset(mapOf("mouse" to 5)) }
    private val order = Order("o1", "alice", "mouse", 2)

    @AfterTest fun close() = inventory.close()

    @Test fun reservesStock() = assertEquals(Outcome.Reserved(3), inventory.reserve(order))

    @Test fun rejectsWhenShort() =
        assertEquals(Outcome.OutOfStock(5), inventory.reserve(order.copy(quantity = 6)))

    @Test fun ignoresRedeliveredOrder() {
        inventory.reserve(order)
        assertEquals(Outcome.Duplicate, inventory.reserve(order))
        assertEquals(Outcome.Reserved(2), inventory.reserve(order.copy(orderId = "o2", quantity = 1)))
    }

    @Test fun instancesShareStock() {
        Inventory.connect(schema = "test").use { other -> other.reserve(order) }
        assertEquals(Outcome.Reserved(1), inventory.reserve(order.copy(orderId = "o2")))
    }

    @Test fun refusesNonPositiveQuantity() {
        assertFailsWith<IllegalArgumentException> { inventory.reserve(order.copy(quantity = 0)) }
    }
}
