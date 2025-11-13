# LittleHorse Platform Demo

This repo contains a demo of the LittleHorse Platform.

## Running the App

Let's run this demo!

### System Setup

First, let's set up the system. This will:

1. Deploy the LittleHorse Kernel, Pony ID, Kafka, and Kafka Connect.
2. Download and install the LittleHorse Sink Connectors for Apache Kafka Connect into our Kafka Connect container.
3. Configure Kafka topics, deploy the connector, and configure the LittleHorse `Tenant` to use the Output Topic.

```
./setup.sh
```

### Run the Code

First, let's start up some Task Workers to simulate pre-existing microservices in your environment:

```
cd workers
./gradlew quarkusDev
```

Next, take a look at the dashboard on `http://localhost:8080` and click on `TaskDef`s. You should see a few `TaskDef`s available!

Now, let's create our `WfSpec` so that we can run it. This will also create an additional `TaskDef` called `ship-item`.

```
cd workflow
./gradlew quarkusDev
```

### Run the `WfRun`

Kick off the workflow with `lhctl`:

```
lhctl run process-order email dave@ramsey.com item porsche
```

And you can also do it by producing a record to Kafka:

```
docker run --rm -it --network=host apache/kafka:4.1.0 kafka-console-producer.sh --bootstrap-server localhost:9092 --topic orders
```

In that interactive console, paste some records like the following:

```
{"email": "obi-wan@jedi.temple", "item": "lightsaber"}
```

### Cleanup

```
./cleanup.sh
```