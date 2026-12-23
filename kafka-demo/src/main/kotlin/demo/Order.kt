package demo

import kotlinx.serialization.Serializable

@Serializable
data class Order(val orderId: String, val customerId: String, val item: String, val quantity: Int)

sealed interface Outcome {
    data class Reserved(val remaining: Int) : Outcome
    data class OutOfStock(val available: Int) : Outcome
    data object Duplicate : Outcome
}

