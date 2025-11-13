package io.littlehorse.demo;

import io.littlehorse.quarkus.task.LHTask;
import io.littlehorse.sdk.common.LHLibUtil;
import io.littlehorse.sdk.common.proto.ExternalEventDefId;
import io.littlehorse.sdk.common.proto.PutExternalEventRequest;
import io.littlehorse.sdk.common.proto.WfRunId;
import io.littlehorse.sdk.common.proto.LittleHorseGrpc.LittleHorseBlockingStub;
import io.littlehorse.sdk.worker.LHTaskMethod;
import io.littlehorse.sdk.worker.WorkerContext;

import java.time.Duration;

@LHTask
public class ShippingTask {

    private final LittleHorseBlockingStub client;

    public ShippingTask(LittleHorseBlockingStub client) {
        this.client = client;
    }

    @LHTaskMethod("ship-item")
    public String shipItem(String itemId, String customerEmail, WorkerContext context) {
        new Thread(() -> simulateDeliveryWebhook(context.getWfRunId())).start();

        return "Shipped item " + itemId + " to customer " + customerEmail;
    }

    // In real life most shipping services send you a webhook which notifies you that the package was
    // delivered. In this case, we are going to 
    private void simulateDeliveryWebhook(WfRunId wfRunId) {
        try {
            Thread.sleep(Duration.ofSeconds(20));
        } catch(InterruptedException exn) {}

        client.putExternalEvent(PutExternalEventRequest.newBuilder()
                .setWfRunId(wfRunId)
                .setExternalEventDefId(ExternalEventDefId.newBuilder().setName("item-arrived"))
                .setContent(LHLibUtil.objToVarVal(true))
                .build());
    }
}
