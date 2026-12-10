/*
This class is created for QA to test an Integration Status scenario where "In Progress" is getting updated to "In Progress and Further Updates"
This class is not required in any other environment.
*/
public class WoliQuantityUpdaterTest implements Queueable {

    private Id woliId;
    private Integer iteration;
    private Integer maxIterations;

    public WoliQuantityUpdaterTest(Id woliId, Integer iteration, Integer maxIterations) {
        this.woliId = woliId;
        this.iteration = iteration;
        this.maxIterations = maxIterations;
    }

    public void execute(QueueableContext qc) {

        Integer claimQty;

        if (Math.mod(iteration, 3) == 0) {
            claimQty = 3;
        } else if (Math.mod(iteration, 2) == 0) {
            claimQty = 2;
        } else {
            claimQty = 1;
        }

        WorkOrderLineItem woli = new WorkOrderLineItem(
            Id = woliId,
            ClaimQuantity__c = claimQty
        );

        update woli;

        System.debug(
            'Iteration=' + iteration +
            ', ClaimQuantity=' + claimQty
        );

        if (iteration < maxIterations) {
            System.enqueueJob(
                new WoliQuantityUpdaterTest(
                    woliId,
                    iteration + 1,
                    maxIterations
                )
            );
        }
    }
}