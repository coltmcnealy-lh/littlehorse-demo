package io.littlehorse.demo;

import io.littlehorse.quarkus.task.LHTask;
import io.littlehorse.sdk.worker.LHTaskMethod;

@LHTask
public class FetchPriceTask {

    @LHTaskMethod("fetch-price")
    public double fetchPrice(String itemId) {
        return 20_000.0; //hard-code to 20k
    }
}
