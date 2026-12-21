import xml.etree.ElementTree as ET


def evaluate_request(policy_file: str, request_xml: str) -> str:
    policy = ET.parse(policy_file).getroot()
    req = ET.fromstring(request_xml)

    req_role = req.findtext("Subject/Role", default="")
    req_status = req.findtext("Subject/Status", default="active")
    req_resource = req.findtext("Resource", default="")
    req_action = req.findtext("Action", default="")

    # Target check: a policy only applies to the resource it protects.
    target_resource = policy.findtext("Target/Resource")
    if target_resource and target_resource != req_resource:
        return build_response("NotApplicable", "Resource does not match policy target")

    # Collect every rule whose conditions all match the request.
    permits, denies = [], []
    for rule in policy.findall("Rule"):
        if rule_matches(rule.find("Condition"), req_role, req_status, req_action):
            if rule.attrib.get("Effect") == "Deny":
                denies.append(rule.attrib.get("RuleId"))
            elif rule.attrib.get("Effect") == "Permit":
                permits.append(rule.attrib.get("RuleId"))

    # deny-overrides: one matching Deny wins over any number of Permits,
    # whatever the order of the rules in the file.
    algorithm = policy.attrib.get("RuleCombiningAlgId", "deny-overrides")
    if algorithm == "deny-overrides":
        if denies:
            return build_response("Deny", f"Blocked by rule: {denies[0]}")
        if permits:
            return build_response("Permit", f"Evaluated via: {permits[0]}")
    else:
        raise ValueError(f"Unsupported combining algorithm: {algorithm}")

    # No rule matched: deny by default (fail closed).
    return build_response("Deny", "Evaluated via: DefaultDeny")


def rule_matches(cond, role: str, status: str, action: str) -> bool:
    """A rule matches when every condition it declares is satisfied.
    A condition that is absent from the rule does not restrict it."""
    if cond is None:
        return True
    cond_role = cond.findtext("SubjectRole")
    cond_status = cond.findtext("AccountStatus")
    cond_actions = cond.findtext("AllowedActions")

    if cond_role is not None and cond_role != role:
        return False
    if cond_status is not None and cond_status != status:
        return False
    if cond_actions is not None and action not in cond_actions.split(","):
        return False
    return True


def build_response(decision: str, reason: str) -> str:
    return f"""<Response>
    <Result>
        <Decision>{decision}</Decision>
        <StatusMessage>{reason}</StatusMessage>
    </Result>
</Response>"""
