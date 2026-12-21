import sys
import xml.etree.ElementTree as ET
from pdp import evaluate_request


PATIENT_RECORDS = {
    "101": "Patient: Ali | Diagnosis: Mild Flu | Prescription: Rest & Fluids"
}


def build_request(role: str, status: str, resource: str, action: str) -> str:
    # Built with ElementTree, not an f-string: values are escaped, so a
    # role such as "doctor</Role>..." cannot inject extra XML elements.
    req = ET.Element("Request")
    subject = ET.SubElement(req, "Subject")
    ET.SubElement(subject, "Role").text = role
    ET.SubElement(subject, "Status").text = status
    ET.SubElement(req, "Resource").text = resource
    ET.SubElement(req, "Action").text = action
    return ET.tostring(req, encoding="unicode")


def get_patient_record(user_role: str, user_status: str, action: str, record_id: str,
                       resource: str = "patient-record", policy_file: str = "policy.xml"):
    # 1. PEP builds an XML authorization request from application context
    request_xml = build_request(user_role, user_status, resource, action)

    # 2. PEP asks the PDP for a decision
    response_xml = evaluate_request(policy_file, request_xml)
    print(f"--- Request: role={user_role}, status={user_status}, "
          f"action={action}, resource={resource} ---")
    print(response_xml)

    # 3. PEP enforces the decision: only an explicit Permit releases data
    decision = ET.fromstring(response_xml).findtext("Result/Decision")
    if decision == "Permit":
        print(f"[APP DATA]: {PATIENT_RECORDS.get(record_id)}\n")
    else:
        print("[APP ERROR]: 403 Forbidden - Access Denied by PEP.\n")


SCENARIOS = {
    # Task 2: the three supplied test cases
    "task2": [
        dict(user_role="nurse", user_status="active", action="read"),
        dict(user_role="nurse", user_status="active", action="write"),
        dict(user_role="doctor", user_status="suspended", action="read"),
    ],
    # Task 3a: inactive accounts are denied (doctor and nurse)
    "task3a": [
        dict(user_role="doctor", user_status="inactive", action="read"),
        dict(user_role="nurse", user_status="inactive", action="write"),
        dict(user_role="doctor", user_status="active", action="read"),
    ],
    # Task 3b: doctors are denied, even though a Permit rule exists
    "task3b": [
        dict(user_role="doctor", user_status="active", action="read"),
        dict(user_role="nurse", user_status="active", action="write"),
    ],
    # Task 4: resource outside the policy target
    "task4": [
        dict(user_role="doctor", user_status="active", action="read", resource="lab-result"),
        dict(user_role="doctor", user_status="active", action="read", resource="patient-record"),
    ],
}

if __name__ == "__main__":
    scenario = sys.argv[1] if len(sys.argv) > 1 else "task2"
    policy = sys.argv[2] if len(sys.argv) > 2 else "policy.xml"
    for case in SCENARIOS[scenario]:
        get_patient_record(record_id="101", policy_file=policy, **case)
