#!/bin/bash
cd /home/runner/workspace

if [ ! -f .classpath ] || [ build.gradle -nt .classpath ]; then
    echo "Building classpath..."
    ./gradlew -q classes printClasspath 2>/dev/null | tail -1 > .classpath
fi

CLASSPATH=$(cat .classpath)
export PORT=${PORT:-5000}

echo "Starting SpikeTrade Web Server on port $PORT..."
java -cp "$CLASSPATH" com.spiketrade.web.WebMain
