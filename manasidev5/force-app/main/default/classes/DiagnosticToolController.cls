public with sharing class DiagnosticToolController {

    @AuraEnabled
    public static void handleSors(String handlerName, List<DTSor> sors) {
        IDTSorResultHandler handler = DTIntegrationPicklist.getDtSorHandler(handlerName);
        if (handler == null) {
            String message = 'Unknown SOR result handler: ' + handlerName;
            AuraHandledException ex = new AuraHandledException(message);
            ex.setMessage(message);
            throw ex;
        }
        handler.handle(sors);
    }
}