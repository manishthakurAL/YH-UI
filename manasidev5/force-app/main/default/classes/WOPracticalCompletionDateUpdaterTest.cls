/*
This class is created for QA to test an Integration Status scenario where "In Progress" is getting updated to "In Progress and Further Updates"
This class is not required in any other environment.
*/
public class WOPracticalCompletionDateUpdaterTest implements Queueable {

    private Id workOrderId;
    private Integer iteration;
    private Integer maxIterations;

    public WOPracticalCompletionDateUpdaterTest(
        Id workOrderId,
        Integer iteration,
        Integer maxIterations
    ) {
        this.workOrderId = workOrderId;
        this.iteration = iteration;
        this.maxIterations = maxIterations;
    }

    public void execute(QueueableContext qc) {

        Datetime practicalValue;
		String subjectValue;
        String statusValue;
        if (Math.mod(iteration, 3) == 0) {
            practicalValue = Datetime.now().addMinutes(3);
            subjectValue = 'Testing-333';
            statusValue = 'Completed';
        } else if (Math.mod(iteration, 2) == 0) {
            practicalValue = Datetime.now().addMinutes(2);
            subjectValue = 'Testing-222';
            statusValue = 'In Progress';
        } else {
            practicalValue = Datetime.now().addMinutes(1);
            subjectValue = 'Testing-111';
            statusValue = 'Completed';
        }

        WorkOrder wo = new WorkOrder(
            Id = workOrderId,
            PracticalCompletionDateForOrchard__c = practicalValue
            //Subject = subjectValue
            //Status = statusValue
        );

        update wo;

        System.debug(
            'Iteration=' + iteration +
            ', PracticalCompletionDateForOrchard__c=' + practicalValue
        );

        // Chain next execution
        if (iteration < maxIterations) {
            System.enqueueJob(
                new WOPracticalCompletionDateUpdaterTest(
                    workOrderId,
                    iteration + 1,
                    maxIterations
                )
            );
        }
    }
}