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

Let's run our application (we use the [LittleHorse Quarkus Extension](https://github.com/littlehorse-enterprises/lh-quarkus) to make our lives easier here). This will:

* Register a few Task Workers and create `TaskDef`s with the LittleHorse Server.
* Registera `WfSpec` in the LH Server.

```
cd workflow
./gradlew quarkusDev
```

Next, take a look at the dashboard on `http://localhost:8080` and explore the `WfSpec` and `TaskDef`s.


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

### Execute User Tasks

If you open the Pony ID Console at `http://localhost:3000` you can log in as follows:

* User: `my-admin-user`
* Password: `1234`

You'll see a single `UserTaskDef`. If you run a workflow for email `dave@ramsey.com` you'll see that there is an approval step (this is because Dave Ramsey never borrows money, so he has a low credit score!). You might also find that `WfRun` as stuck in `RUNNING` in the dashboard.

Execute the `UserTaskRun` by first assigning it to yourself (the admin view is a little tricky!) then you can see the `WfRun` move to the shipping phase on the dashboard (`http://localhost:8080`).

### Cleanup

```
./cleanup.sh
```
