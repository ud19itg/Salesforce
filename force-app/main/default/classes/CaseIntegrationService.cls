public class CaseIntegrationService {
    public static void fetchAndInsertCases() {
        String endpoint = 'http://demo4859590.mockable.io/case-create'; 
        HttpResponse res = CalloutHandler.makeCallout('GET', endpoint, null);

        if (res.getStatusCode() == 200) {
            List<Case> casesToInsert = createCasesFromJson(res.getBody());
            if (!casesToInsert.isEmpty()) {
                insert casesToInsert;
            }
        } else {
            System.debug('Error: ' + res.getBody());
        }
    }

    public static List<Case> createCasesFromJson(String jsonString) {
        List<Case> caseList = new List<Case>();
        Map<String, Object> root = (Map<String, Object>) JSON.deserializeUntyped(jsonString);
        Map<String, Object> requests = (Map<String, Object>) root.get('requests');
        Map<String, Object> lineItems = (Map<String, Object>) root.get('lineItems');

        for (String reqId : requests.keySet()) {
            Map<String, Object> reqDetails = (Map<String, Object>) requests.get(reqId);
            String lineItemId = (String) reqDetails.get('lineItemId');
            Map<String, Object> lineItem = (Map<String, Object>) lineItems.get(lineItemId);
            Map<String, Object> customer = (Map<String, Object>) lineItem.get('customer');
            Map<String, Object> item = (Map<String, Object>) lineItem.get('item');
            Map<String, Object> address = (Map<String, Object>) lineItem.get('mailingAddress');

            Case c = new Case();
            c.Subject = 'Order ID: ' + lineItem.get('orderId');
            c.Status = (String) reqDetails.get('status');
            //c.ContactPhone = (String) customer.get('phoneNumber');
            c.SuppliedName = (String) customer.get('name');
            c.SuppliedEmail = (String) customer.get('email');
            c.Description = 'Product: ' + item.get('title') +
                            '\nBrand: ' + item.get('brand') +
                            '\nModel: ' + item.get('modelNumber') +
                            '\nCategory: ' + item.get('category') +
                            '\nAddress: ' + address.get('address') +
                            '\nCity: ' + address.get('city') +
                            '\nPostal Code: ' + address.get('postalCode');
            caseList.add(c);
        }

        return caseList;
    }
}