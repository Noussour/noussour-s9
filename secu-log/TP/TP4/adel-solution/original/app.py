

import xml.etree.ElementTree as ET
from pdp import evaluate_request


PATIENT_RECORDS = {
    "101": "Patient: Ali | Diagnosis: Mild Flu | Prescription: Rest & Fluids"
}

def get_patient_record(user_role: str, user_status: str, action: str, record_id: str):
    # 1. PEP builds an XML authorization request from application context
    request_xml = f"""<Request>
        <Subject>
            <Role>{user_role}</Role>
            <Status>{user_status}</Status>
        </Subject>
        <Resource>patient-record</Resource>
        <Action>{action}</Action>
    </Request>"""

    
    response_xml = evaluate_request("policy.xml", request_xml)
    print(f"--- Request: role={user_role}, status={user_status}, action={action} ---")
    print(response_xml)

    
    decision = ET.fromstring(response_xml).findtext("Result/Decision")
    if decision == "Permit":
        print(f"[APP DATA]: {PATIENT_RECORDS.get(record_id)}\n")
    else:
        print("[APP ERROR]: 403 Forbidden - Access Denied by PEP.\n")

if __name__ == "__main__":
    
    get_patient_record(user_role="nurse", user_status="active", action="read", record_id="101")

    
    get_patient_record(user_role="nurse", user_status="active", action="write", record_id="101")

    
    get_patient_record(user_role="doctor", user_status="suspended", action="read", record_id="101")
    
