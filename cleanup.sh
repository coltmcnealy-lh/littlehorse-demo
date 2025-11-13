#!/bin/bash

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
cd ${SCRIPT_DIR}

rm -r connector-jars
rm -r lh-kafka-connect-*.zip

docker kill lh-user-tasks-bridge-standalone ; docker rm lh-standalone
docker kill kafka-connect ; docker rm kafka-connect
