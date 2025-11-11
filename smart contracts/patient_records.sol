// SPDX-License-Identifier: MIT
pragma solidity ^0.8.3;

contract PatientRecordSystem 
{
    address public admin;
    mapping(address => bool) private isHospital; //Ethereum addresses of hospitals and doctors can be mapped
    mapping(address => bool) private isDoctor;  // to real world entities and be enumerated, hence declared private
    mapping(address => bool) public isPatient; // Patient id is simply an Ethereum address which cannot be traced to an individual, hence can be declared public
    mapping(address => mapping(address => bool)) public hasConsent;

    function checkIsDoctor(address _doctor) public view returns (bool) 
    {
        require(msg.sender == admin || msg.sender == _doctor, "Unauthorized");
        return isDoctor[_doctor];
    }

    function checkIsHospital(address _hospital) public view returns (bool) 
    {
        require(msg.sender == admin || msg.sender == _hospital, "Unauthorized");
        return isHospital[_hospital];
    }
    
    struct PatientRecord //groups related information about a single patient record
    {
        uint256 recordID;
        address patient; //Ethereum address of the patient it belongs to
        address uploader; //Ethereum address of the hospital that uploaded the record
        string recordDetails; //text description of the patient's record
        uint256 timestamp; //timestamp of when the record was added to the chain
    }

    PatientRecord[] private records; 

    modifier onlyAdmin() 
    {
        require(msg.sender == admin, "Only admin"); //controls access, only admin allowed to access
        _;
    }

    modifier onlyHospital() 
    {
        require(isHospital[msg.sender], "Only hospital"); //controls access, only hospital allowed to access
        _;
    }

    modifier onlyDoctor() 
    {
        require(isDoctor[msg.sender], "Only doctor"); //controls access, only doctor allowed to access
        _;
    }

    modifier onlyPatient() 
    {
        require(isPatient[msg.sender], "Only patient"); //controls access, only patient allowed to access
        _;
    }

    modifier onlyAuthorized(address patient) 
    {
        require(
            msg.sender == patient ||
            (isDoctor[msg.sender] && hasConsent[patient][msg.sender]) || //controls access, only doctor that has consent is allowed to access
            msg.sender == admin,
            "Not authorized to view records"
        );
        _;
    }

    constructor() 
    {
        admin = msg.sender;
    }

    function addHospital(address _hospital) public onlyAdmin 
    {
        isHospital[_hospital] = true;
    }

    function addDoctor(address _doctor) public onlyAdmin 
    {
        isDoctor[_doctor] = true;
    }

    function addPatient(address _patient) public onlyAdmin 
    {
        isPatient[_patient] = true;
    }

    function addPatientRecord
    (
        address patient,
        string memory recordDetails
    ) public onlyHospital 
    {
        uint256 recordID = records.length;
        records.push(PatientRecord(
            {
                recordID: recordID,
                patient: patient,
                uploader: msg.sender,
                recordDetails: recordDetails,
                timestamp: block.timestamp
            }));
    }

    
    function getPatientRecords(address patient)
        public
        view
        onlyAuthorized(patient) //only an authorized patient can make a call for records
        returns (PatientRecord[] memory)
    {
        uint256 recordCount = records.length;
        uint256 patientRecordCount = 0;
        for (uint256 i = 0; i < recordCount; i++) //checks how many records match the given patient address
        {
            if (records[i].patient == patient) {
                patientRecordCount++;
            }
        }

        PatientRecord[] memory patientRecords = new PatientRecord[](patientRecordCount);
        uint256 index = 0;
        for (uint256 i = 0; i < recordCount; i++) //creates an array of the required size
        { 
            if (records[i].patient == patient) {
                patientRecords[index] = records[i];
                index++;
            }
        }
        return patientRecords;
    }

    function setConsent(address doctor, bool consent) public onlyPatient 
    {
        hasConsent[msg.sender][doctor] = consent;
    }

    function requestAccess(address patient) view  public onlyDoctor 
    {
        require(hasConsent[patient][msg.sender], "Consent not granted");
        // Access logic (now handled by onlyAuthorized)
    }
}