#set document(title: "Software Security - Practical Lab 4", author: "HADJ ARAB Adel")
#set page(
  paper: "a4",
  margin: (x: 2cm, y: 2.1cm),
  footer: context [
    #set text(8.5pt, fill: gray)
    HADJ ARAB Adel · 222231482117 · Lab 4 #h(1fr) #counter(page).display("1 / 1", both: true)
  ],
)
#set text(size: 10.5pt)
#set par(justify: true, leading: 0.62em)
#set heading(numbering: "1.1")
#show heading.where(level: 1): it => block(above: 1.4em, below: 0.8em, text(14pt, fill: rgb("#7f1d1d"), it))
#show heading.where(level: 2): it => block(above: 1.1em, below: 0.6em, text(11.5pt, fill: rgb("#991b1b"), it))
#show raw: set text(font: "Menlo", size: 8.6pt)
#show raw.where(block: false): box.with(fill: rgb("#f1f5f9"), inset: (x: 3pt), outset: (y: 3pt), radius: 2pt)
#set table(stroke: 0.5pt + rgb("#cbd5e1"), inset: 6pt)
#show table.cell.where(y: 0): set text(weight: "bold")

// A terminal transcript: first line is the command typed, the rest is the output.
#let terminal(file, title: none) = {
  let lines = read(file).trim().split("\n")
  let cmd = lines.first().trim("$ ", at: start)
  let out = lines.slice(1).join("\n")
  block(width: 100%, radius: 5pt, clip: true, stroke: 0.5pt + rgb("#334155"), breakable: true)[
    #block(width: 100%, fill: rgb("#1e293b"), inset: (x: 8pt, y: 5pt))[
      #text(fill: rgb("#ef4444"), "●") #text(fill: rgb("#f59e0b"), "●") #text(fill: rgb("#22c55e"), "●")
      #h(6pt) #text(8pt, fill: rgb("#94a3b8"), if title == none { "terminal" } else { title })
    ]
    #block(width: 100%, fill: rgb("#0f172a"), inset: 9pt, above: 0pt)[
      #set par(justify: false)
      #set text(font: "Menlo", size: 8.6pt)
      #text(fill: rgb("#4ade80"), "adel@mac:~/lab4$ ")#text(fill: rgb("#f8fafc"), cmd)
      #v(2pt)
      #text(fill: rgb("#cbd5e1"), raw(out, block: true))
    ]
  ]
}

#let code(file, lang: "python") = block(
  width: 100%, fill: rgb("#f8fafc"), stroke: 0.5pt + rgb("#cbd5e1"), radius: 4pt, inset: 8pt,
)[
  #text(8pt, fill: gray, file) \
  #raw(read(file), lang: lang, block: true)
]

#let answer(body) = block(
  width: 100%, inset: 8pt, radius: 2pt,
  fill: rgb("#fef2f2"), stroke: (left: 3pt + rgb("#dc2626")), body,
)

// ------------------------------------------------------------------ title
#align(center)[
  #text(10pt, fill: gray)[University of Science and Technology Houari Boumediene · College of Computer Science]
  #v(0.3cm)
  #text(20pt, weight: "bold")[Software Security · Practical Lab 4]
  #v(0.1cm)
  #text(12pt)[Externalized access control: PEP, PDP and XML policy]
  #v(0.4cm)
  #table(
    columns: 2, stroke: none, align: left,
    [*Student*], [HADJ ARAB Adel],
    [*Student ID*], [222231482117],
    [*Module*], [Software Security (Sécurité de Logiciel)],
  )
]

#v(0.3cm)
#outline(title: [Contents], depth: 2, indent: auto)

== Files delivered

#table(
  columns: (auto, 1fr),
  [File], [Content],
  [`original/`], [The three supplied files, unchanged (used for Task 1 and Task 2).],
  [`solution/pdp.py`], [PDP rewritten: generic rule matching and explicit _deny-overrides_.],
  [`solution/app.py`], [PEP: `resource` and `policy_file` parameters, test scenarios, XML built safely.],
  [`solution/policy_task3a.xml`], [Policy + rule `DenyInactive`.],
  [`solution/policy_task3b.xml`], [Policy + `DenyInactive` + `DenyDoctorAccess`.],
  [`run_all.sh`], [Runs every step; each terminal capture of this report is in `outputs/`.],
)

// ------------------------------------------------------------------ Task 1
= Task 1: Understanding the application

The application follows the XACML architecture. The *PEP* (`app.py`) intercepts the access, describes it as an XML request and enforces the answer. The *PDP* (`pdp.py`) only decides, from the rules stored in the *policy* (`policy.xml`).

*1. Which function in `app.py` creates the authorization request?*
#answer[`get_patient_record(user_role, user_status, action, record_id)`. It builds the `<Request>` document (Subject with Role and Status, Resource, Action) from the application context, then passes it to `evaluate_request`.]

*2. Which function in `pdp.py` evaluates the request?*
#answer[`evaluate_request(policy_file, request_xml)`. It parses the policy and the request, checks the policy target, walks through the rules and returns an XML `<Response>` built by `build_response`.]

*3. What is the default decision in `pdp.py`? Why is this a useful security default?*
#answer[The default is `Deny` (`decision = "Deny"`, `matched_rule = "DefaultDeny"`). This is the *fail-safe default* / _default deny_ principle: access is granted only if a rule explicitly allows it. A request that no rule foresees (new role, new action, typo in a policy) is refused instead of silently allowed, so a mistake in the policy costs availability, never confidentiality of the patient record.]

*5. What does the PDP return when the requested resource does not match the policy target?*
#answer[It stops before evaluating any rule and returns `NotApplicable` with the message `Resource does not match policy target`. This policy simply does not speak about that resource.]

*6. Which component displays the patient record: the PEP or the PDP?*
#answer[The *PEP* (`app.py`). The PDP never touches `PATIENT_RECORDS`; it returns only a decision. The PEP prints the record only when the decision is `Permit`, and returns `403 Forbidden` for any other value (`Deny`, `NotApplicable`, …).]

Supplied policy, used as a reference for the next tasks:
#code("original/policy.xml", lang: "xml")

// ------------------------------------------------------------------ Task 2
= Task 2: The three supplied test cases

== Prediction from the XML rules

- *Test 1, nurse / active / read.* `AllowDoctorAccess` does not match (role). `AllowNurseWrite` matches the role but allows only `write`. `DenySuspended` does not match (status is `active`). No Permit rule matches, so the *default decision Deny* stays: `DefaultDeny`.
- *Test 2, nurse / active / write.* `AllowNurseWrite` matches role and action, so the decision becomes `Permit`. `DenySuspended` does not apply. Result: *Permit*.
- *Test 3, doctor / suspended / read.* `AllowDoctorAccess` matches first and sets the decision to `Permit`, but `DenySuspended` matches the status and returns `Deny` at once. Result: *Deny*, because the explicit Deny overrides the earlier Permit.

== Execution

#terminal("outputs/task2_original.txt", title: "Task 2 · supplied app.py, pdp.py, policy.xml")

== Comparison

#table(
  columns: (auto, auto, auto, auto, auto, auto, 1fr),
  [Test], [Role], [Status], [Action], [Predicted], [Actual], [Deciding rule],
  [1], [nurse], [active], [read], [Deny], [Deny], [none matches, `DefaultDeny`],
  [2], [nurse], [active], [write], [Permit], [Permit], [`AllowNurseWrite`],
  [3], [doctor], [suspended], [read], [Deny], [Deny], [`DenySuspended` (overrides `AllowDoctorAccess`)],
)

All predictions match the actual output. In test 1 no Permit rule matches, so the variable `decision` is never changed and keeps its initial value `Deny`: the PEP answers `403 Forbidden`.

// ------------------------------------------------------------------ Task 3
= Task 3: Adding authorization rules

== Limitation of the supplied PDP

Before adding rules, the supplied PDP was examined. It treats the two kinds of rules differently:

- a *Deny* rule is tested *only* on `AccountStatus` (`cond_status == req_status`), its role and action are ignored;
- a *Permit* rule is tested *only* on role and action, its status is ignored.

So a rule like "deny doctors" (a Deny rule on a role) is *silently ignored*. The proof: the supplied PDP evaluated with the final Task 3 policy still lets an active doctor in.

#terminal("outputs/task3b_original_pdp.txt", title: "supplied pdp.py + policy with DenyDoctorAccess")

The PDP was therefore rewritten (`solution/pdp.py`). A rule now matches when *every condition it declares* is satisfied (role, status, actions), whatever its effect. The matching rules are collected, then combined with the algorithm declared in the policy (`RuleCombiningAlgId="deny-overrides"`). If no rule matches, the default stays `Deny`.

#code("solution/pdp.py")

== Rule 1: deny inactive accounts

Rule added at the end of the policy (`solution/policy_task3a.xml`):

```xml
<Rule RuleId="DenyInactive" Effect="Deny">
    <Condition>
        <AccountStatus>inactive</AccountStatus>
    </Condition>
</Rule>
```

Test with an inactive doctor, an inactive nurse, and an active doctor as a control case:

#terminal("outputs/task3a.txt", title: "Task 3 · DenyInactive")

*Interpretation.* The inactive doctor would be allowed by `AllowDoctorAccess`, and the inactive nurse by `AllowNurseWrite`, but `DenyInactive` matches both and wins. The active doctor is not affected: the new rule only targets the `inactive` status.

== Rule 2: deny doctors

Rule added (`solution/policy_task3b.xml`):

```xml
<Rule RuleId="DenyDoctorAccess" Effect="Deny">
    <Condition>
        <SubjectRole>doctor</SubjectRole>
    </Condition>
</Rule>
```

Test with an active doctor requesting `read` (and a nurse as a control case):

#terminal("outputs/task3b.txt", title: "Task 3 · DenyDoctorAccess")

*Interaction with the doctor's Permit rule.* For an active doctor who reads, *two rules match at the same time*: `AllowDoctorAccess` (Permit) and `DenyDoctorAccess` (Deny). The two rules are in conflict, and the result depends only on the rule-combining algorithm. With _deny-overrides_ the Deny wins and the doctor gets `403 Forbidden`; `AllowDoctorAccess` becomes dead code. The nurse role is not concerned by the new rule and keeps its `write` access.

== How to enforce "Deny overrides Permit"

The policy already declares `RuleCombiningAlgId="deny-overrides"`, but the supplied PDP never reads this attribute: its behavior only _looks_ like deny-overrides because it returns at the first matching Deny. The rewritten PDP enforces it explicitly:

+ evaluate *all* the rules and keep two lists, matching Permits and matching Denies;
+ if *at least one Deny* matches, return `Deny`, whatever the number or order of Permits;
+ else, if a Permit matches, return `Permit`;
+ else return the default `Deny`.

*Justification.*
- *Order independence.* The decision no longer depends on the position of the rules in the XML file. An administrator who adds a restriction (suspended, inactive, banned role) at any place in the file is sure it applies.
- *Least privilege and fail-safe.* A Deny expresses an explicit security constraint; a Permit is a general grant. When both apply, the safe choice is to refuse: a wrong refusal is an availability problem, a wrong grant is a confidentiality breach on medical data.
- *Consistency with XACML.* The algorithm is read from `RuleCombiningAlgId`, as in XACML, so the policy file stays the single source of truth. An unknown algorithm raises an error instead of being guessed.

// ------------------------------------------------------------------ Task 4
= Task 4: Experimenting with the policy target

The PEP now accepts a `resource` parameter. A doctor requests `lab-result` instead of `patient-record`; the same request on `patient-record` is the control case.

#terminal("outputs/task4.txt", title: "Task 4 · resource outside the target")

*Recorded decision:* `NotApplicable`, message `Resource does not match policy target`.

*Justification.* The `<Target>` of a policy says which requests it is about. It is checked *before* the rules: `lab-result` is not `patient-record`, so the policy has no opinion and no rule is even evaluated (the doctor's Permit rule is not used). `NotApplicable` is different from `Deny`: it means "this policy does not cover this request", not "this request is forbidden". The PEP still answers `403 Forbidden`, because it releases data *only* on an explicit `Permit`. This is the correct, fail-closed behavior: a resource that no policy covers must never be accessible by accident.

// ------------------------------------------------------------------ Extra
= Additional finding: XML injection in the PEP

The supplied PEP builds the request with an f-string. A value that contains XML is inserted as markup, not as text. A *suspended* user whose role field contains the payload below injects a first `<Subject>` with `Status = active`; the PDP reads the first `Subject` it finds and grants access:

#terminal("outputs/injection_original.txt", title: "supplied app.py · injection")

The suspended user reads the medical record. The fix (`solution/app.py`, `build_request`) builds the request with `xml.etree.ElementTree`, which escapes `<`, `>` and `&`. The payload becomes a plain (unknown) role string, and the real status is evaluated:

#terminal("outputs/injection_fixed.txt", title: "solution/app.py · same payload")

#code("solution/app.py")

= Conclusion

The lab shows the value of separating *decision* (PDP) from *enforcement* (PEP): rules change in `policy.xml` without touching the application. It also shows that this separation is only safe if the PDP really implements the semantics written in the policy. The supplied PDP ignored role conditions on Deny rules and did not read the combining algorithm; the rewritten version evaluates every declared condition and applies _deny-overrides_ explicitly. Default deny, the target check (`NotApplicable`) and a PEP that only opens on `Permit` keep the system fail-closed, and building the request with an XML library closes the injection path.
