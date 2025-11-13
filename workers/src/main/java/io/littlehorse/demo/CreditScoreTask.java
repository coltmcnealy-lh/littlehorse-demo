package io.littlehorse.demo;

import io.littlehorse.quarkus.task.LHTask;
import io.littlehorse.sdk.worker.LHTaskMethod;
import io.littlehorse.sdk.worker.WorkerContext;

@LHTask
public class CreditScoreTask {

    @LHTaskMethod("fetch-credit-score")
    public Double fetchCreditScore(String customerEmail, WorkerContext context) {

        // In real life this often makes a call to an external API which can be flakey. Let's simulate
        // that in order to demonstrate the retry capability.
        if (context.getAttemptNumber() == 0) {
            throw new RuntimeException("Oh no! The external API threw an error");
        }

        if (customerEmail.equals("dave@ramsey.com")) {
            // Dave doesn't ever borrow money, so he has low credit.
            return 300.0;
        }
        return 800.0;
    }
}
