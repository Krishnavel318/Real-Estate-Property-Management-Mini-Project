public class MaintenanceRequestTriggerHandler {

    public static void beforeInsert(List<Maintenance_Request__c> newRequests) {

        // 1. Collect only requests WITHOUT vendor
        List<Maintenance_Request__c> requestsToAssign = new List<Maintenance_Request__c>();

        for (Maintenance_Request__c req : newRequests) {
            if (req.Vendor__c == null) {
                requestsToAssign.add(req);
            }
        }

        // Nothing to assign
        if (requestsToAssign.isEmpty()) {
            return;
        }

        // 2. Fetch all vendors
        List<Vendor__c> vendors = [
            SELECT Id FROM Vendor__c
        ];

        if (vendors.isEmpty()) {
            return;
        }

        // 3. Initialize workload map
        Map<Id, Integer> vendorWorkload = new Map<Id, Integer>();
        for (Vendor__c v : vendors) {
            vendorWorkload.put(v.Id, 0);
        }

        // 4. Count existing maintenance requests per vendor
        for (AggregateResult ar : [
            SELECT Vendor__c vendorId, COUNT(Id) total
            FROM Maintenance_Request__c
            WHERE Vendor__c != null
            GROUP BY Vendor__c
        ]) {
            vendorWorkload.put(
                (Id) ar.get('vendorId'),
                (Integer) ar.get('total')
            );
        }

        // 5. Assign least-loaded vendor
        for (Maintenance_Request__c req : requestsToAssign) {

            Id selectedVendor;
            Integer minCount = 999999;

            for (Id vendorId : vendorWorkload.keySet()) {
                if (vendorWorkload.get(vendorId) < minCount) {
                    minCount = vendorWorkload.get(vendorId);
                    selectedVendor = vendorId;
                }
            }

            req.Vendor__c = selectedVendor;

            // increment local count for fair distribution
            vendorWorkload.put(selectedVendor, minCount + 1);
        }
    }
}