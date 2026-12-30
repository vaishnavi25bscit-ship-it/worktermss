import 'package:flutter/material.dart';

import 'package:workterms/data/models/employee_responsibility.dart';

/// Practical employee-responsibility topics written in simple language.
const List<EmployeeResponsibilitySection> kEmployeeResponsibilitySections =
    <EmployeeResponsibilitySection>[
  EmployeeResponsibilitySection(
    id: 'responsibility-agreement',
    title: 'Employment Agreement Basics',
    eyebrow: 'Know what you agreed to',
    summary:
        'Your appointment letter and employment contract set expectations for both sides. Read them carefully and keep copies.',
    icon: Icons.description_rounded,
    accent: Color(0xFF2E5FA8),
    overview:
        'An employment agreement records the role, joining date, salary structure, probation, working hours, leave, notice period and confidentiality rules. As an employee, you are expected to understand these terms and follow them. If something is unclear or changes later, ask for the variation in writing instead of relying on verbal promises.',
    obligations: <String>[
      'Read your offer, appointment letter and any annexures before accepting or joining.',
      'Provide accurate personal, education and previous-employment details.',
      'Follow the role, reporting line, working hours and location stated in your agreement.',
      'Understand your probation, confirmation and notice-period commitments.',
      'Ask for any change in salary, role or terms to be confirmed in writing.',
    ],
    agreementExample:
      'An offer letter states a three-month probation, Rs 6,00,000 annual CTC and a 30-day notice period during probation. The employee accepts those terms and later gets confirmation in writing after the review period.',
    policyExample:
      'If the company moves the team to a hybrid schedule, a written policy update explains which days are office days. Employees are expected to follow the updated attendance and availability rules.',
    actionSteps: <String>[
      'Keep a signed copy of your offer and appointment letter.',
      'Note important dates: joining, probation end, salary revision and notice period.',
      'Ask HR to explain any clause or deduction you do not understand.',
      'Request written confirmation whenever your manager promises a change.',
    ],
    relatedGuideId: 'duty-legal',
    relatedTermIds: <String>[
      'employment-contract',
      'appointment-letter',
      'probation-period',
      'notice-period',
      'confidentiality-clause',
    ],
  ),
  EmployeeResponsibilitySection(
    id: 'responsibility-conduct',
    title: 'Workplace Policies & Conduct',
    eyebrow: 'Everyday behaviour at work',
    summary:
        'Workplace policies explain how to behave professionally, treat colleagues respectfully and use company systems responsibly.',
    icon: Icons.policy_rounded,
    accent: Color(0xFF6A5AA8),
    overview:
        'Policies turn good intentions into clear expectations. A code of conduct, anti-harassment policy, IT acceptable-use policy and social media policy help everyone work safely and fairly. Employees are expected to read the policies that apply to them, complete required training and ask questions when a situation is not covered.',
    obligations: <String>[
      'Treat colleagues, clients and visitors with respect and avoid harassment or discrimination.',
      'Follow the code of conduct, dress code and attendance rules for your workplace.',
      'Use company devices, email and internet for authorised work and protect passwords.',
      'Avoid conflicts of interest and disclose gifts, side work or relationships when required.',
      'Use social media responsibly and do not share confidential company information.',
    ],
    agreementExample:
      'The appointment letter says the employee must follow all company policies in force from time to time. When the IT policy is updated, the employee completes the short acknowledgement in the HR portal.',
    policyExample:
      'An employee receives a valuable gift from a vendor. The gifts and hospitality policy sets a value limit and requires the employee to declare the gift to the compliance team within 48 hours.',
    actionSteps: <String>[
      'Find the policies you are expected to follow in the HR portal or policy handbook.',
      'Complete policy acknowledgements and training when HR assigns them.',
      'Ask your manager or HR before accepting a gift or taking outside work.',
      'Report harassment, unsafe behaviour or policy concerns through the proper channel.',
    ],
    relatedGuideId: 'duty-fair-treatment',
    relatedTermIds: <String>[
      'code-of-conduct',
      'attendance-policy',
      'it-acceptable-use-policy',
      'social-media-policy',
      'anti-harassment-policy',
      'conflict-of-interest',
    ],
  ),
  EmployeeResponsibilitySection(
    id: 'responsibility-time',
    title: 'Time, Attendance & Leave Responsibilities',
    eyebrow: 'Be dependable with time',
    summary:
        'Showing up on time, recording attendance honestly and applying for leave properly keep work fair for you and your team.',
    icon: Icons.schedule_rounded,
    accent: Color(0xFF1B8A8F),
    overview:
        'Attendance and leave rules protect both the employee and the team. Employees are expected to follow shift timings, record attendance accurately, inform managers about absence and apply for leave through the approved process. Taking leave is a right when it is approved; giving reasonable notice and following the policy are the responsibilities that go with it.',
    obligations: <String>[
      'Work the agreed hours and follow the attendance and shift-scheduling rules.',
      'Punch in or record attendance honestly; never mark attendance for someone else.',
      'Inform your manager promptly if you are unwell or cannot report to work.',
      'Apply for leave in advance through the official system and keep approvals.',
      'Return from breaks, leave and long absence by the agreed date or inform HR.',
    ],
    agreementExample:
      'The appointment letter states working hours of 9:30 am to 6:30 pm and five working days a week. The employee follows the shift, records attendance daily and applies for planned leave at least seven days in advance.',
    policyExample:
      'The leave policy requires a sick note for absence beyond two days. An employee admitted to hospital uploads the discharge summary and keeps HR informed while recovering.',
    actionSteps: <String>[
      'Check your shift timing and attendance method during your first week.',
      'Apply for planned leave early and keep a copy of the approval.',
      'Inform your manager quickly on unexpected absence and update the HR record.',
      'Review your payslip and attendance summary for errors each month.',
    ],
    relatedGuideId: 'duty-salary',
    relatedTermIds: <String>[
      'attendance-policy',
      'leave-policy',
      'working-hours',
      'overtime',
      'leave-without-pay',
    ],
  ),
  EmployeeResponsibilitySection(
    id: 'responsibility-performance',
    title: 'Performance, Honesty & Company Property',
    eyebrow: 'Deliver work with integrity',
    summary:
        'Perform your duties honestly, protect company information and assets, and raise problems early rather than hiding them.',
    icon: Icons.task_alt_rounded,
    accent: Color(0xFFB8892B),
    overview:
        'Employees are expected to do the work they are assigned with reasonable skill and care, follow lawful instructions and be honest about progress or mistakes. You should also protect the employer’s confidential information, intellectual property and equipment. At the same time, your own work records, payslips and personal data deserve accurate handling.',
    obligations: <String>[
      'Perform assigned duties with reasonable skill and keep your manager updated on progress.',
      'Follow lawful and safe instructions and meet agreed deadlines or explain delays early.',
      'Protect confidential information, client data and company intellectual property.',
      'Take care of laptops, passes, tools and other company property entrusted to you.',
      'Declare conflicts of interest and avoid using company resources for personal business.',
    ],
    agreementExample:
      'A designer creates a new product interface during work hours on a company laptop. The intellectual property clause says such work belongs to the employer, while the employee keeps a copy for their portfolio only if allowed in writing.',
    policyExample:
      'The IT acceptable-use policy prohibits installing unlicensed software. An employee asks the IT team instead of installing a paid design tool from an unofficial website.',
    actionSteps: <String>[
      'Clarify goals, deadlines and priorities with your manager when work is assigned.',
      'Raise mistakes and delays early so the team can help fix them.',
      'Store company data only in approved systems and lock your devices.',
      'Ask before copying, publishing or reusing company material or client information.',
    ],
    relatedGuideId: 'duty-benefits',
    relatedTermIds: <String>[
      'job-description',
      'intellectual-property-clause',
      'confidentiality-clause',
      'it-acceptable-use-policy',
      'data-privacy-policy',
      'performance-appraisal',
    ],
  ),
  EmployeeResponsibilitySection(
    id: 'responsibility-safety',
    title: 'Safety, Respect & Speaking Up',
    eyebrow: 'Keep the workplace safe for everyone',
    summary:
        'Employees share responsibility for a safe, respectful workplace by following safety rules, preventing harassment and reporting concerns honestly.',
    icon: Icons.health_and_safety_rounded,
    accent: Color(0xFF1F8A70),
    overview:
        'A safe workplace depends on everyone. Employees should use safety equipment correctly, follow emergency procedures and avoid risky shortcuts. Respect at work means preventing harassment, supporting colleagues and reporting unsafe or unethical behaviour through the right channel. Reporting a genuine concern in good faith should be treated seriously, not punished.',
    obligations: <String>[
      'Follow safety instructions, use protective equipment and attend safety training.',
      'Report accidents, hazards, damaged equipment and near misses promptly.',
      'Do not work under the influence of alcohol or drugs where safety is affected.',
      'Treat colleagues with dignity and speak up against harassment or bullying.',
      'Report suspected fraud, discrimination or unsafe conduct honestly through the grievance or whistleblower channel.',
    ],
    agreementExample:
      'The employment agreement requires the employee to comply with all safety rules and report accidents immediately. The employee attends fire-safety training and reports a blocked emergency exit the same day.',
    policyExample:
      'An employee receives repeated offensive messages from a colleague. The anti-harassment policy explains that they can contact the Internal Committee and that workplace retaliation is prohibited.',
    actionSteps: <String>[
      'Keep emergency numbers and the Internal Committee or grievance contact details handy.',
      'Use safety gear supplied for your task and report broken equipment.',
      'Write down dates and details when reporting an incident or harassment.',
      'Follow company reporting channels first; use labour or public authorities where needed.',
    ],
    relatedGuideId: 'duty-safety',
    relatedTermIds: <String>[
      'health-and-safety-policy',
      'safe-working-conditions',
      'posh',
      'anti-harassment-policy',
      'whistleblower-policy',
      'substance-abuse-policy',
    ],
  ),
];

EmployeeResponsibilitySection? employeeResponsibilityById(String id) {
  for (final EmployeeResponsibilitySection section
      in kEmployeeResponsibilitySections) {
    if (section.id == id) return section;
  }
  return null;
}
