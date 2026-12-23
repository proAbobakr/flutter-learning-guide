package demo

import org.apache.kafka.clients.admin.Admin
import org.apache.kafka.clients.admin.NewTopic
import org.apache.kafka.clients.consumer.ConsumerRecord
import org.apache.kafka.clients.consumer.KafkaConsumer
import org.apache.kafka.clients.consumer.OffsetAndMetadata
import org.apache.kafka.clients.producer.KafkaProducer
import org.apache.kafka.clients.producer.ProducerRecord
import org.apache.kafka.common.TopicPartition
import org.apache.kafka.common.errors.TopicExistsException
import org.apache.kafka.common.errors.WakeupException
import org.apache.kafka.common.serialization.StringDeserializer
import org.apache.kafka.common.serialization.StringSerializer
import java.time.Duration
import java.util.concurrent.ExecutionException

const val ORDERS = "orders"
const val DEAD_LETTERS = "orders.DLT"

private val servers = System.getenv("KAFKA_SERVERS") ?: "localhost:9092"

fun createTopics() {
    Admin.create(mapOf<String, Any>("bootstrap.servers" to servers)).use { admin ->
        for (topic in listOf(NewTopic(ORDERS, 3, 1.toShort()), NewTopic(DEAD_LETTERS, 1, 1.toShort()))) {
            try {
                admin.createTopics(listOf(topic)).all().get()
                println("created ${topic.name()} (${topic.numPartitions()} partitions)")
            } catch (e: ExecutionException) {
                if (e.cause !is TopicExistsException) throw e
                println("${topic.name()} already exists")
            }
        }
    }
}

fun newProducer() = KafkaProducer(
    mapOf<String, Any>(
        "bootstrap.servers" to servers,
        "acks" to "all",
        "enable.idempotence" to true,
    ),
    StringSerializer(),
    StringSerializer(),
)

/**
 * Reads ORDERS as part of [group] until Ctrl+C. Offsets are committed only after
 * [handle] returns (at-least-once). A record that cannot be parsed or is invalid
 * goes to DEAD_LETTERS so it does not block its partition.
 */
fun consume(group: String, handle: (ConsumerRecord<String, String>) -> Unit) {
    val consumer = KafkaConsumer(
        mapOf<String, Any>(
            "bootstrap.servers" to servers,
            "group.id" to group,
            "enable.auto.commit" to false,
            "auto.offset.reset" to "earliest",
        ),
        StringDeserializer(),
        StringDeserializer(),
    )
    val main = Thread.currentThread()
    Runtime.getRuntime().addShutdownHook(Thread { consumer.wakeup(); main.join() })

    newProducer().use { deadLetters ->
        consumer.use {
            consumer.subscribe(listOf(ORDERS))
            println("[$group] waiting for orders, Ctrl+C to stop")
            try {
                while (true) {
                    for (record in consumer.poll(Duration.ofMillis(500))) {
                        try {
                            handle(record)
                        } catch (e: IllegalArgumentException) {
                            val dead = ProducerRecord(DEAD_LETTERS, record.key(), record.value())
                            dead.headers().add("failed-group", group.toByteArray())
                            deadLetters.send(dead).get()
                            println("[$group] p${record.partition()}@${record.offset()} sent to $DEAD_LETTERS: bad record")
                        }
                        consumer.commitSync(
                            mapOf(
                                TopicPartition(record.topic(), record.partition()) to
                                    OffsetAndMetadata(record.offset() + 1),
                            ),
                        )
                    }
                }
            } catch (_: WakeupException) {
                println("[$group] stopped")
            }
        }
    }
}
