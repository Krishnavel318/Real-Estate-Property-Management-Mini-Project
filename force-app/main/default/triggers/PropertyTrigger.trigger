trigger PropertyTrigger on Property__c (after insert, after update) {

    if (Trigger.isAfter) {
        PropertyTriggerHandler.handleTenantAssignment(
            Trigger.new,
            Trigger.oldMap,
            Trigger.isInsert
        );
    }
}