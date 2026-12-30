import 'package:flutter/material.dart';

import 'package:workterms/data/models/rights_awareness.dart';

/// Employee-rights awareness topics, organised into readable sections.
const List<RightsAwarenessSection> kRightsAwarenessSections =
    <RightsAwarenessSection>[
  RightsAwarenessSection(
    id: 'awareness-pay',
    title: 'Salary & Fair Pay',
    eyebrow: 'Money you have earned',
    summary:
        'You have the right to fair wages, on-time payment and a clear payslip that explains every deduction.',
    icon: Icons.payments_rounded,
    accent: Color(0xFFB8892B),
    overview:
        'Pay is more than the number in your offer letter. Your salary should follow the agreed terms and, in covered workplaces, the minimum wage set by government. Every deduction should be lawful and visible, and equal work should receive equal pay. Understanding your salary structure helps you check that your take-home pay matches what you were promised.',
    rights: <String>[
      'Receive at least the applicable minimum wage in covered employments.',
      'Be paid on the agreed date without unexplained or unauthorised deductions.',
      'Get an itemised payslip showing basic pay, allowances, overtime and deductions.',
      'Receive equal remuneration for the same or similar work, regardless of gender.',
      'Have statutory deductions such as PF, ESI and TDS deposited with the authorities.',
    ],
    example:
        'Priya compares her payslip with her offer letter and notices a deduction she was never told about. She asks HR for the written reason. If the deduction is not authorised by her contract or law, she can ask for it to be corrected and escalate through the grievance process.',
    employerDuty:
        'Employers must pay wages on time, keep accurate wage and attendance records, explain deductions, follow minimum-wage rules and deposit statutory contributions correctly.',
    actionSteps: <String>[
      'Keep your offer letter, salary structure and recent payslips together.',
      'Check basic pay, allowances, overtime and deductions every month.',
      'Ask HR in writing to explain any deduction you do not recognise.',
      'Contact the Labour Commissioner or the relevant authority if wages remain unpaid or unlawfully deducted.',
    ],
    relatedGuideId: 'right-wages',
    relatedTermIds: <String>[
      'minimum-wages',
      'equal-remuneration',
      'salary-slip',
      'net-salary',
      'tds',
      'provident-fund',
    ],
  ),
  RightsAwarenessSection(
    id: 'awareness-leave',
    title: 'Leave & Time Off',
    eyebrow: 'Rest, health and family',
    summary:
        'Leave protects your health, your family and your job. Learn which time off comes from law and which comes from company policy.',
    icon: Icons.beach_access_rounded,
    accent: Color(0xFF1B8A8F),
    overview:
        'Everyone needs time away from work to rest, recover from illness or care for family. Some leave rights are set by labour law, such as earned leave for covered workers and paid maternity leave. Other leave, such as casual, sick or paternity leave, often depends on your company policy. Your employer should apply the leave rules fairly and must not punish you for taking legally protected leave.',
    rights: <String>[
      'Earn leave with wages in covered establishments, generally after the qualifying number of working days.',
      'Take paid maternity leave as provided by law where your establishment is covered.',
      'Use sick, casual and other leave according to your contract and company policy.',
      'Return to work after protected leave without unfair treatment or loss of service.',
      'Know how leave is credited, carried forward, encashed or deducted.',
    ],
    example:
        'A worker in a covered factory has completed the qualifying period and applies for earned leave for a family event. She submits the leave request in advance and keeps a copy of the approval so her attendance and wages are recorded correctly.',
    employerDuty:
        'Employers must maintain leave records, grant leave as per the law and policy, credit leave correctly, and not deny or punish protected leave such as maternity leave.',
    actionSteps: <String>[
      'Read your appointment letter and leave policy to know your leave types and balances.',
      'Apply through the official system and keep a copy of the approval.',
      'Check your payslip and leave balance after long leave or at year end.',
      'Raise a written grievance with HR if approved leave is wrongly treated as absent.',
    ],
    relatedGuideId: 'right-leave',
    relatedTermIds: <String>[
      'earned-leave',
      'sick-leave',
      'casual-leave',
      'maternity-leave',
      'leave-policy',
      'leave-without-pay',
    ],
  ),
  RightsAwarenessSection(
    id: 'awareness-hours',
    title: 'Working Hours & Rest',
    eyebrow: 'Time to live and recover',
    summary:
        'Long hours without breaks or rest harm your health. Covered workers have limits on hours, overtime and weekly rest.',
    icon: Icons.schedule_rounded,
    accent: Color(0xFF2E5FA8),
    overview:
        'Working time rules exist so that work does not consume your health or safety. In covered factories and establishments, the law limits daily and weekly hours, requires rest breaks and a weekly off, and regulates overtime. Your contract and company policy may give you additional rest or flexible arrangements, but they should not take away legal protections that apply to you.',
    rights: <String>[
      'Know the daily and weekly working-hour limits that apply to your workplace.',
      'Take a rest break during long shifts as required by law and policy.',
      'Get weekly rest and compensatory time off where the policy provides it.',
      'Receive overtime pay where applicable and keep a record of extra hours worked.',
      'Refuse unsafe or forced overtime that breaks legal limits or endangers health.',
    ],
    example:
        'A factory worker notices that she has worked twelve days without a weekly off. She checks her attendance register and raises the issue with her supervisor and the safety or grievance committee, asking for the weekly rest due to her.',
    employerDuty:
        'Employers must maintain attendance and overtime registers, schedule rest breaks and weekly offs, pay overtime correctly and ensure working hours do not breach applicable law.',
    actionSteps: <String>[
      'Keep a personal note of your shift timings, breaks and extra hours.',
      'Check your attendance record and payslip for overtime payment.',
      'Raise scheduling concerns with your manager or HR before they become a pattern.',
      'Report persistent hours violations to the grievance committee or labour authority.',
    ],
    relatedGuideId: 'right-hours',
    relatedTermIds: <String>[
      'working-hours',
      'rest-break',
      'weekly-off',
      'overtime',
      'compensatory-off',
    ],
  ),
  RightsAwarenessSection(
    id: 'awareness-safety',
    title: 'Safety, Respect & Dignity',
    eyebrow: 'A workplace where you are protected',
    summary:
        'You have the right to a safe workplace and to be treated with dignity, free from harassment and retaliation.',
    icon: Icons.health_and_safety_rounded,
    accent: Color(0xFF1F8A70),
    overview:
        'Safety is not only about machines and fire exits. A healthy workplace protects your body, your privacy and your dignity. Employers should provide safe equipment, drinking water and sanitation, and clear systems to report hazards or harassment. Sexual harassment is addressed under the POSH Act, and employees who raise genuine concerns should not be punished for speaking up.',
    rights: <String>[
      'Work with safe equipment, protective gear, fire safety and clean facilities.',
      'Be free from sexual harassment and know how to approach the Internal Committee.',
      'Receive protection from retaliation when reporting a hazard, accident or harassment.',
      'Have your personal and medical information kept private and handled with care.',
      'Use the grievance process to report unsafe or disrespectful treatment.',
    ],
    example:
        'An employee reports inappropriate messages from a senior colleague to the company’s Internal Committee and saves copies of the messages. The employer is expected to inquire fairly, keep the process confidential and prevent retaliation.',
    employerDuty:
        'Employers must provide a safe working environment, display safety and POSH information, constitute an Internal Committee where required, and act on harassment or safety complaints without retaliation.',
    actionSteps: <String>[
      'Note the date, time, place and people involved when reporting a concern.',
      'Use the Internal Committee, safety officer, HR or grievance channel in writing.',
      'Keep copies of what you reported and any response you receive.',
      'Seek help from a labour authority or support service if the employer does not act.',
    ],
    relatedGuideId: 'right-safety',
    relatedTermIds: <String>[
      'safe-working-conditions',
      'posh',
      'anti-harassment-policy',
      'grievance-redressal',
      'employee-privacy',
    ],
  ),
  RightsAwarenessSection(
    id: 'awareness-protection',
    title: 'Employment Protection & Social Security',
    eyebrow: 'Long-term security at work',
    summary:
        'Written terms, social security, fair exits and protection from exploitation are part of your long-term safety net.',
    icon: Icons.gavel_rounded,
    accent: Color(0xFFB05A4A),
    overview:
        'Employment protection means the relationship stays clear and fair from joining to exiting. You should receive key terms in writing, including role, pay, hours, leave and notice. Covered employees get social security such as Provident Fund, ESI and gratuity. The law also prohibits child labour and bonded labour, allows workers to organise, and provides remedies when rights are violated or termination is unfair.',
    rights: <String>[
      'Receive written terms covering your role, wages, hours, leave and notice period.',
      'Be enrolled in statutory social security such as PF, ESI and gratuity where eligible.',
      'Get fair notice, full and final settlement and required exit documents.',
      'Form or join trade unions and raise lawful collective or individual grievances.',
      'Be protected from child labour, bonded labour and forced work.',
    ],
    example:
        'An employee resigns after serving her notice period and receives her full and final settlement and relieving letter. She also downloads her EPF passbook to confirm that her monthly contributions were deposited.',
    employerDuty:
        'Employers must issue written terms, enrol eligible employees in statutory schemes, deposit contributions on time, follow lawful notice and exit rules, and respond to grievances.',
    actionSteps: <String>[
      'Keep copies of your appointment letter, revisions and exit documents.',
      'Check your PF and ESI records periodically and raise missing contributions early.',
      'Read the notice period and full-and-final settlement clause before resigning.',
      'Seek guidance from a labour authority or legal support for unfair termination.',
    ],
    relatedGuideId: 'right-protections',
    relatedTermIds: <String>[
      'right-to-written-terms',
      'provident-fund',
      'employee-state-insurance',
      'gratuity',
      'notice-period',
      'termination',
    ],
  ),
];

RightsAwarenessSection? rightsAwarenessById(String id) {
  for (final RightsAwarenessSection section in kRightsAwarenessSections) {
    if (section.id == id) return section;
  }
  return null;
}
