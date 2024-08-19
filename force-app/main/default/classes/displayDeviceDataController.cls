public class displayDeviceDataController {
    
    @AuraEnabled(cacheable=true)
    public static DeviceDownloadWrapper getBaselineData(String monitorSerialNumber, Integer wcdPatientNumber, String reimbursementPatientId, String salesforcePatientId){
        DeviceDownloadWrapper responseWrapper = new DeviceDownloadWrapper();
        try{
            String requestBody = '{"monitorSerialNumber":"' + monitorSerialNumber + '",' +
                '"wcdPatientNumber":"' + wcdPatientNumber  + '",' +
                '"reimbursementPatientId":"' + reimbursementPatientId + '",' +
                '"salesforcePatientId":"' + salesforcePatientId + '"}';
            System.debug('requestbody'+requestBody);
            String wearId;
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            request.setEndpoint('callout:PatientBaselineData');
            request.setMethod('POST');
            request.setHeader('Content-Type', 'application/json');
            request.setBody(requestBody);
            HttpResponse response = http.send(request);
            if (response.getStatusCode() == 200) {
                System.debug('body'+response.getBody());
                List<PatientData> patientDataList = new List<PatientData>();
                patientDataList = (List<PatientData>) JSON.deserialize(response.getBody(), List<PatientData>.class);
                    for (PatientData patientData : patientDataList) {
                        if(patientData.wcdPatientNumber == wcdPatientNumber){
                            wearId = patientData.wearId;
                            break;
                        }
                    }
                    if(wearId!=null){
                        responseWrapper = getBaselineDeviceDownloadData(wcdPatientNumber,wearId);
                    }
                } 
            System.debug('responseWrapperfinal'+responseWrapper);
            return responseWrapper;
        }catch(Exception ex){
            System.debug('error'+ex);
            return responseWrapper;
        }
    }
    @AuraEnabled(cacheable=true)
    public static DeviceDownloadWrapper getBaselineDeviceDownloadData(Integer masterPatientNumber, String wearId){
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint('callout:BaselineDeviceDownloadData'+'?masterPatientNumber=' +masterPatientNumber +'&wearId=' +wearId);
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json');
        HttpResponse response = http.send(request);
        DeviceDownloadWrapper responseWrapper = new DeviceDownloadWrapper();
        if (response.getStatusCode() == 200) {
            responseWrapper = (DeviceDownloadWrapper) JSON.deserialize(response.getBody(), DeviceDownloadWrapper.class);
            System.debug('Callout successful ' + response.getBody());
        } 
        return responseWrapper;
    }
    
    @AuraEnabled(cacheable=true)
    public static Case getOrderDetails(String serialNumber, String patientId){
        
        return [Select Id,Energy1_Joules__c,Energy2_Joules__c,Energy3_Joules__c,Energy4_Joules__c,Energy5_Joules__c,VT_Heart_Rate_BPM__c,VF_Heart_Rate_BPM__c,Service_Type__c from Case where id In(Select Case__c  from Asset where SerialNumber=:serialNumber and Status='Active' and AccountId =:patientId )];
    }
    
    public class PatientData {
        public Integer wcdPatientNumber;
        public String reimbursementPatientId;
        public String monitorSerialNumber;
        public String wearId;
    }
    public class DeviceDownloadWrapper{
        @AuraEnabled
        public PatientInfo patientInfo;
        @AuraEnabled
        public MonitorInfo monitorInfo;
    }
    public class patientInfo{
        @AuraEnabled
        public String wearId;
        @AuraEnabled
        public Datetime lastDownloadDate;
        @AuraEnabled
        public Datetime lastComplianceDate;
        @AuraEnabled
        public String lastMonitorSerialNumber;
        @AuraEnabled
        public String deviceName;
        @AuraEnabled
        public String deviceModel;
        @AuraEnabled
        public String zNumber;
        @AuraEnabled
        public Integer patientNumber;
        @AuraEnabled
        public Integer masterPatientNumber;
        @AuraEnabled
        public Integer softAidId;
        @AuraEnabled
        public String patientFirstName;
        @AuraEnabled
        public String patientMiddleName;
        @AuraEnabled
        public String patientLastName;
        @AuraEnabled
        public Datetime patientDateOfBirth;
        @AuraEnabled
        public String patientHomePhoneNumber;
        @AuraEnabled
        public String patientAddress1;
        @AuraEnabled
        public String patientAddress2;
        @AuraEnabled
        public String patientCity;
        @AuraEnabled
        public String patientState;
        @AuraEnabled
        public String patientZip;
        @AuraEnabled
        public String patientStatus;
        @AuraEnabled
        public String insuranceName;
        @AuraEnabled
        public String physicianName;
        @AuraEnabled
        public String center;
        @AuraEnabled
        public String territory;
        @AuraEnabled
        public String region;
        @AuraEnabled
        public String area;
        @AuraEnabled
        public String analysisFilePath;
        @AuraEnabled
        public String systemId;
    }
    
    public class MonitorInfo {
        @AuraEnabled
        public String wearId;
        @AuraEnabled
        public Datetime eventTimeStamp;
        @AuraEnabled
        public Datetime receivedTimeStamp;
        @AuraEnabled
        public String centerCode;
        @AuraEnabled
        public String firstName;
        @AuraEnabled
        public String lastName;
        @AuraEnabled
        public Decimal pulse1Energy;
        @AuraEnabled
        public Decimal pulse2Energy;
        @AuraEnabled
        public Decimal pulse3Energy;
        @AuraEnabled
        public Decimal pulse4Energy;
        @AuraEnabled
        public Decimal pulse5Energy;
        @AuraEnabled
        public Decimal vfRateThresh;
        @AuraEnabled
        public Decimal vfResponseTime;
        @AuraEnabled
        public Decimal vtRateThresh;
        @AuraEnabled
        public Decimal vtResponseTime;
        @AuraEnabled
        public Boolean healthSurveyEnabled;
        @AuraEnabled
        public Boolean healthSurveyIterationsComplete;
        @AuraEnabled
        public Datetime healthSurveyNextScheduledDate;
        @AuraEnabled
        public Integer healthSurveyPrescribedIterations;
        @AuraEnabled
        public String healthSurveyQuestionsEnabled;
        @AuraEnabled
        public String healthSurveySchedule;
        @AuraEnabled
        public Boolean walktestEnabled;
        @AuraEnabled
        public Decimal walkTestFatigueThreshold;
        @AuraEnabled
        public Boolean walkTestIterationsComplete;
        @AuraEnabled
        public Datetime walkTestNextScheduledDate;
        @AuraEnabled
        public Integer walkTestPrescribedIterations;
        @AuraEnabled
        public Datetime walkTestPreviousStartTime;
        @AuraEnabled
        public Decimal walkTestShortnessOfBreathThreshold;
        @AuraEnabled
        public Datetime firstDownloadDate;
        @AuraEnabled
        public String leadPreference;
        @AuraEnabled
        public String trendMetrics;
        @AuraEnabled
        public Decimal sleepTimeStart;
        @AuraEnabled
        public Decimal sleepTimeEnd;
        @AuraEnabled
        public Decimal responseTimeExt;
        @AuraEnabled
        public String preconfirmation;
        @AuraEnabled
        public String walkTestSchedule;
        
        
    }
    
}