package io.littlehorse.demo;

import io.littlehorse.quarkus.task.LHTask;
import io.littlehorse.sdk.worker.LHTaskMethod;

@LHTask
public class EmailTask {

    @LHTaskMethod("send-email")
    public String sendEmail(String recipient, String subject, String body) {
        String result = "Sent " + subject + "\n " + body + " \n to " + recipient;
        // TODO: Use SendGrid
        System.out.println(result);
        return result;
    }
}
