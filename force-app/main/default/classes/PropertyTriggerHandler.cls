public class PropertyTriggerHandler {

    public static void handleTenantAssignment(
        List<Property__c> newList,
        Map<Id, Property__c> oldMap,
        Boolean isInsert
    ) {
        List<Task> tasksToInsert = new List<Task>();

        for (Property__c newProp : newList) {

            // CASE 1: Tenant entered during record creation
            if (isInsert && newProp.Tenant__c != null) {
                tasksToInsert.add(createTask(newProp));
            }

            // CASE 2: Tenant entered during update
            if (!isInsert && oldMap != null) {
                Property__c oldProp = oldMap.get(newProp.Id);

                if (
                    oldProp.Tenant__c == null &&
                    newProp.Tenant__c != null
                ) {
                    tasksToInsert.add(createTask(newProp));
                }
            }
        }

        if (!tasksToInsert.isEmpty()) {
            insert tasksToInsert;
        }
    }

    private static Task createTask(Property__c prop) {
        return new Task(
            Subject = 'Generate Lease Agreement',
            WhatId = prop.Id,
            Status = 'Not Started'
        );
    }
}