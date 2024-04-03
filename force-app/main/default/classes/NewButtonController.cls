public class NewButtonController {

    private final String layoutNamesByRtIdsInString;

    public NewButtonController() {
        String query = '' +
                'SELECT Layout.Name, RecordTypeId' +
                ' FROM ProfileLayout' +
                ' WHERE TableEnumOrId=\'Contact\'' +
                ' AND ProfileId=\'' + UserInfo.getProfileId() + '\'';

        String body = toolingAPISOQL(query);
        System.debug(body);

        Map<String, String> layoutContactNameByRecordTypeIds;
        if (String.isNotBlank(body)) {
            LayoutRecord data = new LayoutRecord().parse(body);

            layoutContactNameByRecordTypeIds = new Map<String, String>();
            for (Record record : data.records) {
                if (!layoutContactNameByRecordTypeIds.containsKey(record.Layout.Name)) {
                    String recordTypeKey = record.RecordTypeId == null ? 'all' : record.RecordTypeId;
                    layoutContactNameByRecordTypeIds.put(recordTypeKey, record.Layout.Name);
                }
            }
        }
        layoutNamesByRtIdsInString = JSON.serialize(layoutContactNameByRecordTypeIds);
    }

    public String getLayoutNamesByRtIdsInString() {
        return layoutNamesByRtIdsInString;
    }

    private static String toolingAPISOQL(String query) {
        String baseURL = Url.getSalesforceBaseUrl().toExternalForm();
        baseURL += '/services/data/v41.0/tooling/query?q=';
        return HttpCallout.restGet(
                baseURL + (query.replace(' ', '+')),
                'GET',
                UserInfo.getSessionId());
    }

    public class LayoutRecord {

        public Integer size { get; set; }
        public Integer totalSize { get; set; }
        public Boolean done { get; set; }
        public Object queryLocator { get; set; }
        public String entityTypeName { get; set; }
        public List<Record> records { get; set; }

        public LayoutRecord parse(String json) {
            return (LayoutRecord) System.JSON.deserialize(json, LayoutRecord.class);
        }
    }

    public class Layout {
        public Attributes attributes { get; set; }
        public String Name { get; set; }
    }

    public class Attributes {
        public String type_Z { get; set; }
        public String url { get; set; }
    }

    public class Record {
        public Attributes attributes { get; set; }
        public Layout Layout { get; set; }
        public String RecordTypeId { get; set; }
    }
}