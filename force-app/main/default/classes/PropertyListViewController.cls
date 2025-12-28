public with sharing class PropertyListViewController {
    
    @AuraEnabled(cacheable=true)
    public static List<Property__c> getProperties(
        Integer pageSize,
        Integer pageNumber,
        Decimal minRent,
        Decimal maxRent,
        String status,
        String furnishing
    ) {
        Integer offsetValue = (pageNumber - 1) * pageSize;

        String soql =
            'SELECT Id, Name, Rent__c, Status__c, Furnishing_Status__c ' +
            'FROM Property__c WHERE Id != null';

        if (minRent != null) {
            soql += ' AND Rent__c >= :minRent';
        }
        if (maxRent != null) {
            soql += ' AND Rent__c <= :maxRent';
        }
        if (status != null && status != '') {
            soql += ' AND Status__c = :status';
        }
        if (furnishing != null && furnishing != '') {
            soql += ' AND Furnishing_Status__c = :furnishing';
        }

        soql += ' ORDER BY CreatedDate DESC';
        soql += ' LIMIT :pageSize OFFSET :offsetValue';

        return Database.query(soql);
    }


}