package io.littlehorse.demo;

import io.littlehorse.quarkus.task.LHUserTaskForm;
import io.littlehorse.sdk.usertask.annotations.UserTaskField;

@LHUserTaskForm(ApprovalForm.APPROVE_USER_TASK)
public class ApprovalForm {

    public static final String APPROVE_USER_TASK = "verify-credit-check";

    @UserTaskField(
            displayName = "Approved?",
            description = "Reply 'true' if this credit check is approved.")
    public boolean isApproved;
}
