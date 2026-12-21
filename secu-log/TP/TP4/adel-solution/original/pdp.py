

import xml.etree.ElementTree as ET

def evaluate_request(policy_file: str, request_xml: str) -> str:
    policy = ET.parse(policy_file).getroot()
    req = ET.fromstring(request_xml)

    
    req_role = req.findtext("Subject/Role", default="")
    req_status = req.findtext("Subject/Status", default="active")
    req_resource = req.findtext("Resource", default="")
    req_action = req.findtext("Action", default="")

    
    target_resource = policy.findtext("Target/Resource")
    if target_resource and target_resource != req_resource:
        return build_response("NotApplicable", "Resource does not match policy target")

    decision = "Deny"  
    matched_rule = "DefaultDeny"

    
    for rule in policy.findall("Rule"):
        rule_id = rule.attrib.get("RuleId")
        effect = rule.attrib.get("Effect")
        cond = rule.find("Condition")

        cond_role = cond.findtext("SubjectRole")
        cond_actions = cond.findtext("AllowedActions")
        cond_status = cond.findtext("AccountStatus")

        
        if effect == "Deny" and cond_status == req_status:
            return build_response("Deny", f"Blocked by rule: {rule_id}")

        
        if effect == "Permit":
            role_match = (cond_role == req_role)
            action_match = cond_actions and (req_action in cond_actions.split(","))
            if role_match and action_match:
                decision = "Permit"
                matched_rule = rule_id

    return build_response(decision, f"Evaluated via: {matched_rule}")

def build_response(decision: str, reason: str) -> str:
    return f"""<Response>
    <Result>
        <Decision>{decision}</Decision>
        <StatusMessage>{reason}</StatusMessage>
    </Result>
</Response>"""
