Endorsements


POST
/api/Endorsements/GetChangeInGeneralInfo


Parameters
Try it out
No parameters

Request body

application/json
Example Value
Schema
{
  "PolicyNo": "string",
  "InsuredIdNo": "string"
}
Responses
Code	Description	Links
200	
OK


---------



POST
/api/Endorsements/SubmitChangeInGeneralInfo


Parameters
Try it out
No parameters

Request body

application/json
Example Value
Schema
{
  "PolicyNo": "string",
  "Insured_MobileNo": "string",
  "Insured_EmailId": "string",
  "Insured_BuildingNo": 0,
  "Insured_PostalCode": 0,
  "Insured_AdditionalCode": 0,
  "Insured_UnitNo": 0,
  "Insured_DistName": "string",
  "Insured_StreetName": "string",
  "ProductCode": "string"
}
Responses
Code	Description	Links
200	
OK


-----------------



POST
/api/Endorsements/MotorCancellationRequest


Parameters
Try it out
No parameters

Request body

application/json
Example Value
Schema
{
  "RegNo": "string",
  "PolicyNo": "string",
  "InsuredId": "string",
  "CancellationDate": "2025-11-01T13:37:11.888Z"
}
Responses
Code	Description	Links
200	
OK



-----------------



POST
/api/Endorsements/MotorCancellationSubmit


Parameters
Try it out
No parameters

Request body

application/json
Example Value
Schema
{
  "PolicyNo": "string",
  "CancellationDate": "2025-11-01T13:37:26.145Z",
  "CancellationReasonCode": 0,
  "IBANNumber": "string"
}
Responses
Code	Description	Links
200	
OK




-------------------------












POST
/api/Endorsements/UpdateSequenceNo


Parameters
Try it out
No parameters

Request body

application/json
Example Value
Schema
{
  "PolicyNo": "string",
  "InsuredIdNo": "string",
  "SequenceNo": "string"
}
Responses
Code	Description	Links
200	
OK



----------------------



POST
/api/Endorsements/MedmalCancellationRequest


Parameters
Try it out
No parameters

Request body

application/json
Example Value
Schema
{
  "RegNo": "string",
  "PolicyNo": "string",
  "InsuredId": "string",
  "CancellationDate": "2025-11-01T13:37:52.411Z"
}
Responses
Code	Description	Links
200	
OK




----------------------------



POST
/api/Endorsements/MedmalCancellationSubmit


Parameters
Try it out
No parameters

Request body

application/json
Example Value
Schema
{
  "PolicyNo": "string",
  "CancellationDate": "2025-11-01T13:38:08.361Z",
  "CancellationReasonCode": 0,
  "IBANNumber": "string",
  "CancellationDescription": "string",
  "CancellationImages": {
    "ImageTitle": "string",
    "ImageMedia": "string"
  }
}
Responses
Code	Description	Links
200	
OK




-------------------------------------

POST
/api/Endorsements/ChangeinHospitalAndProfession


Parameters
Try it out
No parameters

Request body

application/json
Example Value
Schema
{
  "PolicyNo": "string",
  "InsuredId": "string",
  "HospitalCode": 0,
  "ProfessionCode": 0
}
Responses
Code	Description	Links
200	
OK


----------------------

