global class LeaseExpiryScheduler implements Schedulable {

    global void execute(SchedulableContext sc) {
        Date targetDate = Date.today().addMonths(1);

        List<Lease_Agreement__c> leases = [
            SELECT Tenant__r.Email__c
            FROM Lease_Agreement__c
            WHERE End_Date__c = :targetDate
        ];

        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();

        for(Lease_Agreement__c la : leases) {
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(new String[]{ la.Tenant__r.Email__c });
            mail.setSubject('Lease Expiry Reminder');
            mail.setPlainTextBody('Your lease expires in one month.');
            mails.add(mail);
        }

        Messaging.sendEmail(mails);
    }
}