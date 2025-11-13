#!/bin/bash

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
cd ${SCRIPT_DIR}

VERSION='0.15.0'
ARTIFACT=lh-kafka-connect-${VERSION}
VOLUME_DIR=${SCRIPT_DIR}/connector-jars

# First, run the LittleHorse Kernel Standalone Image, which gives us:
# - The LH Server
# - The LH Dashboard
# - Apache Kafka
docker run --pull always --name lh-user-tasks-bridge-standalone --rm -d \
  -p 8080:8080 \
  -p 8888:8888 \
  -p 8089:8089 \
  -p 3000:3000 \
  -p 2023:2023 \
  -p 9092:9092 \
  ghcr.io/littlehorse-enterprises/lh-user-tasks-bridge-backend/lh-user-tasks-bridge-standalone:latest

# Next, download and extract the LittleHorse Kafka Connectors so we can
# mount them into the Kafka Connect worker using a volume.
wget https://github.com/littlehorse-enterprises/lh-kafka-connect/releases/download/v${VERSION}/${ARTIFACT}.zip \
    -O ${SCRIPT_DIR}/${ARTIFACT}.zip
mkdir -p ${VOLUME_DIR}

unzip ${SCRIPT_DIR}/${ARTIFACT}.zip -d ${VOLUME_DIR}/${ARTIFACT}

# Next, we run a Kafka Connect image using a volume mount to add the connectors
# to the Class Path. We'll use Strimzi's image.
docker run --name kafka-connect -d --rm --net=host \
    -v ${SCRIPT_DIR}:/lh \
    apache/kafka:4.1.0 \
    /opt/kafka/bin/connect-standalone.sh \
    /lh/connect-standalone-config.properties /lh/wfrun-sink-connector-config.properties

# Lastly, we wait until Kafka is up and running and then we create the topics.
docker run --rm -it --net=host apache/kafka:4.1.0 \
    /opt/kafka/bin/kafka-topics.sh --bootstrap-server localhost:9092 --create \
    --topic orders

docker run --rm -it --net=host apache/kafka:4.1.0 \
    /opt/kafka/bin/kafka-topics.sh --bootstrap-server localhost:9092 --create \
    --topic my-cluster_default_execution

docker run --rm -it --net=host apache/kafka:4.1.0 \
    /opt/kafka/bin/kafka-topics.sh --bootstrap-server localhost:9092 --create \
    --topic my-cluster_default_execution

# Wait for LittleHorse server to be ready
echo "Waiting for LittleHorse server to be ready..."
MAX_ATTEMPTS=60
ATTEMPT=1
SLEEP_INTERVAL=5

while [ $ATTEMPT -le $MAX_ATTEMPTS ]; do
    echo "Attempt $ATTEMPT/$MAX_ATTEMPTS: Checking if LittleHorse is ready..."
    
    if lhctl whoami > /dev/null 2>&1; then
        echo "LittleHorse server is ready!"
        break
    fi
    
    if [ $ATTEMPT -eq $MAX_ATTEMPTS ]; then
        echo "ERROR: LittleHorse server did not become ready after $((MAX_ATTEMPTS * SLEEP_INTERVAL)) seconds"
        exit 1
    fi
    
    echo "LittleHorse not ready yet, waiting ${SLEEP_INTERVAL} seconds..."
    sleep $SLEEP_INTERVAL
    ATTEMPT=$((ATTEMPT + 1))
done

# Enable the Output Topic on our Tenant
lhctl put tenant default --all-entity-events

echo "Setup completed successfully!"
