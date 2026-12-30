import 'package:workterms/data/models/glossary_practice_question.dart';

/// Interactive glossary practice questions covering all six term collections.
///
/// Every question has one best answer, a plain-language explanation shown
/// immediately after answering, and a linked glossary term for further review.
const List<GlossaryPracticeQuestion> kGlossaryPracticeQuestions =
    <GlossaryPracticeQuestion>[
  // Employment Contracts
  GlossaryPracticeQuestion(
    id: 'practice-probation',
    categoryId: 'contracts',
    termId: 'probation-period',
    question:
        'A new joiner is reviewed for suitability during the first six months. What is this period called?',
    options: <String>[
      'Garden leave',
      'Probation period',
      'Notice period',
      'Sabbatical',
    ],
    correctIndex: 1,
    explanation:
        'A probation period is an initial trial period, commonly three to six months, when a new employee is assessed. Confirmation usually follows a satisfactory review, and notice terms may be shorter during probation.',
  ),
  GlossaryPracticeQuestion(
    id: 'practice-offer-letter',
    categoryId: 'contracts',
    termId: 'offer-letter',
    question:
        'Which document formally invites a candidate to join on stated terms such as role, salary and joining date?',
    options: <String>[
      'Relieving letter',
      'Experience certificate',
      'Offer letter',
      'Salary slip',
    ],
    correctIndex: 2,
    explanation:
        'An offer letter offers employment on stated terms and becomes binding when accepted. It usually points to a fuller employment contract or appointment letter with detailed policies.',
  ),
  GlossaryPracticeQuestion(
    id: 'practice-non-compete',
    categoryId: 'contracts',
    termId: 'non-compete-clause',
    question:
        'What does a non-compete clause mainly try to restrict?',
    options: <String>[
      'Sharing your salary with colleagues',
      'Taking earned leave during notice',
      'Joining or starting a competing business',
      'Claiming reimbursement for travel',
    ],
    correctIndex: 2,
    explanation:
        'A non-compete clause restricts working for a competitor or starting a similar business. Restrictions during employment are generally easier to enforce than broad post-employment restraints.',
  ),

  // Salary & Benefits
  GlossaryPracticeQuestion(
    id: 'practice-ctc',
    categoryId: 'salary',
    termId: 'ctc',
    question:
        'Which statement best describes CTC (Cost to Company)?',
    options: <String>[
      'The exact amount credited to your bank each month',
      'Only the basic salary in your payslip',
      'The total annual cost an employer incurs for employing you',
      'The tax refund you receive at year end',
    ],
    correctIndex: 2,
    explanation:
        'CTC is the employer’s total annual cost, including fixed pay, allowances, employer PF, gratuity provision and variable pay. Your monthly take-home pay is lower after deductions and because some CTC parts are not paid monthly.',
  ),
  GlossaryPracticeQuestion(
    id: 'practice-net-salary',
    categoryId: 'salary',
    termId: 'net-salary',
    question:
        'Gross salary is Rs 50,000 and deductions total Rs 5,000. What is the net salary?',
    options: <String>['Rs 55,000', 'Rs 50,000', 'Rs 45,000', 'Rs 5,000'],
    correctIndex: 2,
    explanation:
        'Net salary, or take-home pay, is gross salary minus deductions such as PF, professional tax, TDS and authorised recoveries. Here Rs 50,000 minus Rs 5,000 gives Rs 45,000.',
  ),
  GlossaryPracticeQuestion(
    id: 'practice-gratuity',
    categoryId: 'salary',
    termId: 'gratuity',
    question:
        'Gratuity is generally a lump-sum benefit linked to which factor?',
    options: <String>[
      'The number of leaves you took',
      'Continuous service with the employer',
      'Your commute distance',
      'The number of training sessions attended',
    ],
    correctIndex: 1,
    explanation:
        'Gratuity is a statutory retirement benefit generally payable after at least five years of continuous service. It is usually calculated using basic salary plus dearness allowance and completed years of service.',
  ),

  // Leave & Time Off
  GlossaryPracticeQuestion(
    id: 'practice-casual-leave',
    categoryId: 'leave',
    termId: 'casual-leave',
    question:
        'Which description best fits casual leave?',
    options: <String>[
      'Long paid leave for higher studies or a career break',
      'Short-term leave for personal errands or unexpected needs',
      'Leave taken only after a serious illness',
      'Leave that is always paid at double wages',
    ],
    correctIndex: 1,
    explanation:
        'Casual leave is short-term time off for personal errands, family needs or small emergencies. Its annual quota, carry-forward and approval rules are usually set by company policy.',
  ),
  GlossaryPracticeQuestion(
    id: 'practice-earned-leave',
    categoryId: 'leave',
    termId: 'earned-leave',
    question:
        'How is earned leave usually built up?',
    options: <String>[
      'Automatically credited for every public holiday',
      'Accumulated by working a qualifying number of days in a year',
      'Granted only after five years with no leave',
      'Paid as a bonus at the end of each month',
    ],
    correctIndex: 1,
    explanation:
        'Earned leave, also called privilege or annual leave, accumulates as the employee works and completes the qualifying period. Covered employees can use it for rest and personal needs, and unused leave may be carried forward or encashed under policy.',
  ),
  GlossaryPracticeQuestion(
    id: 'practice-maternity-leave',
    categoryId: 'leave',
    termId: 'maternity-leave',
    question:
        'Under the Maternity Benefit Act, how much paid maternity leave is generally available for the first two children?',
    options: <String>['6 weeks', '12 weeks', '26 weeks', '52 weeks'],
    correctIndex: 2,
    explanation:
        'Eligible women employees in covered establishments are generally entitled to 26 weeks of paid maternity leave for the first two children and 12 weeks for subsequent children, along with other protections such as medical bonus and nursing breaks.',
  ),

  // Employee Rights
  GlossaryPracticeQuestion(
    id: 'practice-minimum-wages',
    categoryId: 'rights',
    termId: 'minimum-wages',
    question:
        'What are minimum wages?',
    options: <String>[
      'The average salary paid by the largest company in a city',
      'The lowest wage an employer is legally required to pay in covered employment',
      'A voluntary bonus decided by the employer',
      'The maximum salary allowed for a manager',
    ],
    correctIndex: 1,
    explanation:
        'Minimum wages are statutory wage floors fixed by government for scheduled employments. The rate varies by state, job category and skill level, and employers must pay at least the notified amount.',
  ),
  GlossaryPracticeQuestion(
    id: 'practice-overtime',
    categoryId: 'rights',
    termId: 'overtime',
    question:
        'A factory worker earns Rs 100 per ordinary hour and works 5 overtime hours. What is the general overtime pay under the Factories Act?',
    options: <String>['Rs 500', 'Rs 750', 'Rs 1,000', 'Rs 1,500'],
    correctIndex: 2,
    explanation:
        'Factory overtime is generally paid at twice the ordinary wage rate. Five hours at Rs 200 per hour equals Rs 1,000. Other roles may follow their contract, state rules or company policy.',
  ),
  GlossaryPracticeQuestion(
    id: 'practice-posh',
    categoryId: 'rights',
    termId: 'posh',
    question:
        'What is the main purpose of the POSH Act, 2013?',
    options: <String>[
      'To fix minimum wages for factories',
      'To prevent and redress sexual harassment of women at the workplace',
      'To regulate working hours in shops',
      'To provide maternity leave to all employees',
    ],
    correctIndex: 1,
    explanation:
        'The POSH Act requires employers to provide a safe workplace, constitute an Internal Committee where required, display information and redress complaints of sexual harassment. Retaliation against complainants is prohibited.',
  ),

  // Workplace Policies
  GlossaryPracticeQuestion(
    id: 'practice-code-of-conduct',
    categoryId: 'policies',
    termId: 'code-of-conduct',
    question:
        'Which document sets expected standards of behaviour, integrity and professionalism at work?',
    options: <String>[
      'Salary slip',
      'Code of Conduct',
      'Relieving letter',
      'Form 16',
    ],
    correctIndex: 1,
    explanation:
        'A code of conduct explains how employees should behave at work, covering respect, conflicts of interest, gifts, harassment, confidentiality and care of company assets. Breaches can lead to disciplinary action.',
  ),
  GlossaryPracticeQuestion(
    id: 'practice-whistleblower',
    categoryId: 'policies',
    termId: 'whistleblower-policy',
    question:
        'An employee reports suspected invoice fraud through the company ethics hotline. Which policy protects this reporting?',
    options: <String>[
      'Dress code policy',
      'Travel and expense policy',
      'Whistleblower policy',
      'Attendance policy',
    ],
    correctIndex: 2,
    explanation:
        'A whistleblower policy encourages good-faith reporting of fraud, bribery, unsafe practices or serious misconduct and prohibits retaliation. It usually provides confidential reporting channels and an investigation process.',
  ),
  GlossaryPracticeQuestion(
    id: 'practice-pip',
    categoryId: 'policies',
    termId: 'performance-improvement-plan',
    question:
        'What is the main feature of a Performance Improvement Plan (PIP)?',
    options: <String>[
      'An automatic promotion without any review',
      'A time-bound plan with specific goals, support and review dates',
      'A one-day warning that cannot be discussed',
      'A policy that replaces the employment contract',
    ],
    correctIndex: 1,
    explanation:
        'A PIP is a structured, documented plan used when performance is below expectations. A fair PIP sets clear measurable goals, offers support such as coaching, schedules reviews and explains the consequences of not improving.',
  ),

  // Termination & Exit
  GlossaryPracticeQuestion(
    id: 'practice-resignation',
    categoryId: 'termination',
    termId: 'resignation',
    question:
        'Who initiates resignation?',
    options: <String>[
      'The employer terminates the employee',
      'The employee voluntarily decides to leave the job',
      'The government closes the company',
      'The court cancels the employment contract',
    ],
    correctIndex: 1,
    explanation:
        'Resignation is the employee’s voluntary decision to end employment, usually by giving written notice as required by the contract. The employee should serve the notice, complete handover and request exit documents.',
  ),
  GlossaryPracticeQuestion(
    id: 'practice-full-final',
    categoryId: 'termination',
    termId: 'full-and-final-settlement',
    question:
        'Which items are typically part of a full and final settlement when an employee leaves?',
    options: <String>[
      'Only the next month’s salary',
      'Final salary, leave encashment, pending dues and recovery of advances',
      'A guaranteed promotion and bonus',
      'Only the employee’s laptop and ID card',
    ],
    correctIndex: 1,
    explanation:
        'Full and final settlement closes all financial accounts on exit. It normally includes final salary, leave encashment, pending bonus or reimbursements, gratuity where eligible, notice pay and deductions for advances or short notice.',
  ),
  GlossaryPracticeQuestion(
    id: 'practice-relieving-letter',
    categoryId: 'termination',
    termId: 'relieving-letter',
    question:
        'What does a relieving letter confirm?',
    options: <String>[
      'Your monthly net salary',
      'That you have been released from duties and completed the exit process',
      'Your annual leave balance for next year',
      'That you have been promoted to manager',
    ],
    correctIndex: 1,
    explanation:
        'A relieving letter is issued by the employer on or after the last working day. It confirms that the employee has been relieved of duties and is commonly requested by the next employer as proof of a clean exit.',
  ),
];

GlossaryPracticeQuestion? glossaryPracticeQuestionById(String id) {
  for (final GlossaryPracticeQuestion question in kGlossaryPracticeQuestions) {
    if (question.id == id) return question;
  }
  return null;
}

/// Questions belonging to one glossary category, in their curated order.
List<GlossaryPracticeQuestion> glossaryPracticeQuestionsForCategory(
  String categoryId,
) {
  return kGlossaryPracticeQuestions
      .where((GlossaryPracticeQuestion question) =>
          question.categoryId == categoryId)
      .toList(growable: false);
}
