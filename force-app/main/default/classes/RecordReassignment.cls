public with sharing class RecordReassignment {

@InvocableMethod(label='Reassign Record Owner' description='Reassigns the ownership of a record to a specified user.')
public static void reassignOwner(List<ReassignOwnerRequest> requests) {
List<SObject> recordsToUpdate = new List<SObject>();

for (ReassignOwnerRequest request : requests) {
// Determine the sObject type from the record ID
Schema.SObjectType sObjectType = request.recordId.getSObjectType();
String sObjectTypeName = sObjectType.getDescribe().getName();

// Dynamically query the record
String query = 'SELECT Id, OwnerId FROM ' + sObjectTypeName + ' WHERE Id = \'' + request.recordId + '\' LIMIT 1';
SObject record = Database.query(query);
record.put('OwnerId', request.userId);
recordsToUpdate.add(record);
}

if (!recordsToUpdate.isEmpty()) {
update recordsToUpdate;
}
}

public class ReassignOwnerRequest {
@InvocableVariable(required=true description='ID of the record to reassign')
public Id recordId;

@InvocableVariable(required=true description='ID of the user to assign the record to')
public Id userId;
}
}