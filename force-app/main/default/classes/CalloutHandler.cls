public class CalloutHandler {

    public static HttpResponse makeCallout(String method, String endpoint, String requestBody) {

        Http http = new Http();

        HttpRequest req = new HttpRequest();

        req.setEndpoint(endpoint);

        req.setMethod(method);

        req.setHeader('Content-Type', 'application/json');

        if (requestBody != null) {

            req.setBody(requestBody);

        }

        return http.send(req);
    }
}