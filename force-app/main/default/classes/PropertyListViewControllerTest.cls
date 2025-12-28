@isTest
public class PropertyListViewControllerTest {

    @testSetup
    static void setupTestData() {

        List<Property__c> props = new List<Property__c>();

        for (Integer i = 1; i <= 40; i++) {
            props.add(new Property__c(
                Name = 'Property ' + i,
                Address__c = 'Address ' + i,
                City__c = 'Chennai',
                State__c = 'Tamil Nadu',
                Postal__c = '6000' + i,
                Country__c = 'India',
                Type__c = (Math.mod(i, 2) == 0) ? 'Residential' : 'Commercial',
                Furnishing_Status__c =
                    (Math.mod(i, 3) == 0) ? 'Furnished' :
                    (Math.mod(i, 3) == 1) ? 'Semi-Furnished' :
                                            'Unfurnished',
                Status__c =
                    (Math.mod(i, 2) == 0) ? 'Available' : 'Occupied',
                Rent__c = 10000 + (i * 500),
                Description__c = 'Test Property ' + i
            ));
        }

        insert props;
    }

    // -------------------------
    // Pagination test
    // -------------------------
    @isTest
    static void testPaginationFirstPage() {

        Test.startTest();
        List<Property__c> results =
            PropertyListViewController.getProperties(
                25,     // pageSize
                1,      // pageNumber
                null,   // minRent
                null,   // maxRent
                null,   // status
                null    // furnishing
            );
        Test.stopTest();

        System.assertEquals(
            25,
            results.size(),
            'First page should return 25 records'
        );
    }

    // -------------------------
    // Filter by Status
    // -------------------------
    @isTest
    static void testFilterByStatus() {

        Test.startTest();
        List<Property__c> results =
            PropertyListViewController.getProperties(
                50,
                1,
                null,
                null,
                'Available',
                null
            );
        Test.stopTest();

        System.assert(
            results.size() > 0,
            'Available properties should be returned'
        );

        for (Property__c p : results) {
            System.assertEquals(
                'Available',
                p.Status__c,
                'Only Available properties should be returned'
            );
        }
    }

    // -------------------------
    // Filter by Furnishing Status
    // -------------------------
    @isTest
    static void testFilterByFurnishing() {

        Test.startTest();
        List<Property__c> results =
            PropertyListViewController.getProperties(
                50,
                1,
                null,
                null,
                null,
                'Furnished'
            );
        Test.stopTest();

        System.assert(
            results.size() > 0,
            'Furnished properties should be returned'
        );

        for (Property__c p : results) {
            System.assertEquals(
                'Furnished',
                p.Furnishing_Status__c
            );
        }
    }

    // -------------------------
    // Filter by Rent Range
    // -------------------------
    @isTest
    static void testFilterByRentRange() {

        Decimal minRent = 15000;
        Decimal maxRent = 20000;

        Test.startTest();
        List<Property__c> results =
            PropertyListViewController.getProperties(
                50,
                1,
                minRent,
                maxRent,
                null,
                null
            );
        Test.stopTest();

        System.assert(
            results.size() > 0,
            'Properties in rent range should be returned'
        );

        for (Property__c p : results) {
            System.assert(
                p.Rent__c >= minRent && p.Rent__c <= maxRent,
                'Rent should be within the specified range'
            );
        }
    }

    // -------------------------
    // Combined Filters
    // -------------------------
    @isTest
    static void testCombinedFilters() {

        Test.startTest();
        List<Property__c> results =
            PropertyListViewController.getProperties(
                50,
                1,
                12000,
                25000,
                'Available',
                'Semi-Furnished'
            );
        Test.stopTest();

        for (Property__c p : results) {
            System.assertEquals('Available', p.Status__c);
            System.assertEquals('Semi-Furnished', p.Furnishing_Status__c);
            System.assert(p.Rent__c >= 12000 && p.Rent__c <= 25000);
        }
    }
}