# Kafka order demo

A small order system in Kotlin: one producer, two independent consumer groups, a dead-letter topic, and Postgres for stock.

```
producer ──> orders (3 partitions, key = customerId) ──┬──> inventory      ──> Postgres
                                                       └──> notifications
                         bad records ──> orders.DLT
```

Requires Docker and JDK 21.

## Run

```bash
docker compose up -d --wait            # Kafka 4.1 (no ZooKeeper) and Postgres
./gradlew installDist
alias app=build/install/kafka-demo/bin/kafka-demo

app setup                              # create topics, reset stock
app inventory                          # terminal 1
app inventory                          # terminal 2: partitions are split between 1 and 2
app notifications                      # terminal 3
app produce 12                         # terminal 4
app poison                             # an unreadable record
```

## Try it

| Do this | You see |
|---|---|
| Stop one `inventory` with Ctrl+C, produce again | The other one takes over its partitions |
| Stop all, produce, then inspect the group | `LAG` grows, nothing is lost |
| Stop all `inventory`, replay (below), start one | Processed orders print `duplicate, ignored` |

```bash
K='docker compose exec -T kafka /opt/kafka/bin'
$K/kafka-consumer-groups.sh --bootstrap-server localhost:9092 --describe --group inventory
$K/kafka-consumer-groups.sh --bootstrap-server localhost:9092 --group inventory \
  --topic orders --reset-offsets --to-earliest --execute
$K/kafka-console-consumer.sh --bootstrap-server localhost:9092 --topic orders.DLT \
  --from-beginning --timeout-ms 5000 --property print.headers=true
```

`app setup` also clears the list of processed orders, so do not run it before a replay.

## Test

```bash
./gradlew test    # needs the compose Postgres running
```

## Limits

This is a learning project: one broker with replication factor 1, a demo database password,
no schema registry, and notifications only print (a replay would "send" them again).
A database error stops the consumer without committing, so the order is redelivered on restart.
