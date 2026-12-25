import '../models/communication_models.dart';

/// Offline bundled real-world English communication lessons and scenarios.
class CommunicationScenarios {
  CommunicationScenarios._();

  static const List<CommunicationScenario> scenarios = [
    CommunicationScenario(
      id: 'comm-deadline-extension',
      title: 'Requesting a Timeline Adjustment',
      context: 'Workplace Email',
      registerTag: 'Polite & Proactive',
      estimatedMinutes: 5,
      situation:
          'You need 24 extra hours to verify report numbers before sending them to your manager.',
      partnerLine:
          'Manager: "Hi, are we still on track to share the Q3 summary by 5 PM today?"',
      speakerPrompt: 'Which reply keeps trust high and states a clear plan?',
      bestChoiceIndex: 1,
      keyPhrases: [
        CommunicationTip(
          phrasePattern: 'I am double-checking [item] so [benefit]...',
          whenToUse: 'Shows quality focus rather than making excuses.',
          exampleLine:
              'I am double-checking the numbers so the client deck is error-free.',
        ),
        CommunicationTip(
          phrasePattern: 'Could I send this by [exact time]?',
          whenToUse: 'Proposes a specific, reliable new deadline politely.',
          exampleLine: 'Could I send the updated draft by 10 AM tomorrow?',
        ),
      ],
      choices: [
        DialogueChoice(
          text: 'I cannot finish it today. I will send it tomorrow.',
          registerLabel: 'Too Blunt',
          feedback:
              'Clear, but sounds abrupt without context or a specific time.',
          whyItWorks:
              'Adding a brief reason and exact time improves confidence.',
        ),
        DialogueChoice(
          text:
              'I am double-checking the final figures so everything is accurate. Could I send this by 10 AM tomorrow?',
          registerLabel: 'Balanced & Professional',
          feedback:
              'Strong choice: explains the quality focus and proposes a concrete deadline.',
          whyItWorks:
              'Pairs accountability with a courteous modal question ("Could I...").',
        ),
        DialogueChoice(
          text: 'Sorry sorry, super busy right now, maybe tomorrow?',
          registerLabel: 'Overly Casual',
          feedback: 'Too informal and uncertain for a manager update.',
          whyItWorks: 'Avoid vague qualifiers like "maybe" in status updates.',
        ),
      ],
    ),
    CommunicationScenario(
      id: 'comm-clarify-meeting',
      title: 'Asking Someone to Repeat Politely',
      context: 'Live Conversation',
      registerTag: 'Courteous & Clear',
      estimatedMinutes: 4,
      situation:
          'During a call, a colleague speaks quickly and you miss a key requirement.',
      partnerLine:
          'Colleague: "So after the vendor call we\'ll split the onboarding checklist and—"',
      speakerPrompt: 'How do you ask for clarification smoothly?',
      bestChoiceIndex: 0,
      keyPhrases: [
        CommunicationTip(
          phrasePattern: 'Just to make sure I captured that right...',
          whenToUse: 'Frames clarification as care for accuracy.',
          exampleLine:
              'Just to make sure I captured that right, did you say Tuesday or Thursday?',
        ),
        CommunicationTip(
          phrasePattern: 'Could you walk me through [part] once more?',
          whenToUse: 'Invites a brief recap without sounding demanding.',
          exampleLine:
              'Could you walk me through the second requirement once more?',
        ),
      ],
      choices: [
        DialogueChoice(
          text:
              'Just to make sure I captured that right, could you repeat the second requirement?',
          registerLabel: 'Collaborative',
          feedback:
              'Excellent: frames the question around accuracy and keeps the conversation warm.',
          whyItWorks:
              'Uses "Just to make sure..." to signal engagement rather than confusion.',
        ),
        DialogueChoice(
          text: 'What? You spoke too fast.',
          registerLabel: 'Confrontational',
          feedback: 'Puts the listener on the defensive.',
          whyItWorks:
              'Focus on confirming understanding instead of blaming speed.',
        ),
        DialogueChoice(
          text: 'Repeat again please.',
          registerLabel: 'Redundant & Abrupt',
          feedback: '"Repeat again" is repetitive and sounds like a command.',
          whyItWorks:
              '"Repeat" already means "say again"; soften with "could you".',
        ),
      ],
    ),
    CommunicationScenario(
      id: 'comm-disagree-respectfully',
      title: 'Sharing a Different Viewpoint',
      context: 'Team Discussion',
      registerTag: 'Constructive',
      estimatedMinutes: 5,
      situation:
          'A teammate suggests skipping user testing to launch two days earlier.',
      partnerLine:
          'Teammate: "If we skip the testing round, we can ship on Wednesday!"',
      speakerPrompt: 'Which response expresses concern respectfully?',
      bestChoiceIndex: 2,
      keyPhrases: [
        CommunicationTip(
          phrasePattern: 'I see the benefit of [goal], though [risk]...',
          whenToUse: 'Validates your teammate before introducing a concern.',
          exampleLine:
              'I see the benefit of launching early, though skipping QA adds risk.',
        ),
        CommunicationTip(
          phrasePattern: 'Could we [practical compromise] first?',
          whenToUse: 'Turns disagreement into a joint problem-solving step.',
          exampleLine: 'Could we run a focused 2-hour check first?',
        ),
      ],
      choices: [
        DialogueChoice(
          text: 'That is a terrible idea and will break everything.',
          registerLabel: 'Harsh',
          feedback: 'Dismisses the teammate directly and shuts down dialogue.',
          whyItWorks:
              'Critique risks objectively rather than labeling the idea.',
        ),
        DialogueChoice(
          text: 'Whatever you say is fine with me.',
          registerLabel: 'Passive',
          feedback: 'Avoids conflict, but hides a real project risk.',
          whyItWorks:
              'Good communicators voice important trade-offs clearly.',
        ),
        DialogueChoice(
          text:
              'I see the benefit of launching early, though skipping testing could create support issues. Could we run a quick 2-hour check first?',
          registerLabel: 'Constructive & Solution-Focused',
          feedback:
              'Ideal: acknowledges the goal, names the risk, and offers a practical compromise.',
          whyItWorks:
              'Acknowledge + concern ("though...") + actionable next step works across teams.',
        ),
      ],
    ),
    CommunicationScenario(
      id: 'comm-interview-intro',
      title: 'Introducing Yourself in an Interview',
      context: 'Job Interview',
      registerTag: 'Confident & Concise',
      estimatedMinutes: 5,
      situation:
          'An interviewer opens with "Tell me about yourself" for a role you really want.',
      partnerLine:
          'Interviewer: "Thanks for joining us today! Could you briefly tell me about yourself?"',
      speakerPrompt: 'Choose the most structured and engaging introduction:',
      bestChoiceIndex: 1,
      keyPhrases: [
        CommunicationTip(
          phrasePattern: 'I currently focus on [role/strength], where I [impact]...',
          whenToUse: 'Starts with your present value instead of old history.',
          exampleLine:
              'I currently lead onboarding projects where I simplified client training.',
        ),
        CommunicationTip(
          phrasePattern: 'Now I am excited to bring [skill] to [company/team].',
          whenToUse: 'Connects your background directly to the role.',
          exampleLine:
              'Now I am excited to bring those communication habits to your product team.',
        ),
      ],
      choices: [
        DialogueChoice(
          text:
              'Well, I was born in Jaipur, went to school there, and honestly I just need a stable job.',
          registerLabel: 'Off-Focus',
          feedback:
              'Includes personal background unrelated to the role and lacks clear strengths.',
          whyItWorks:
              'Interviews work best with Present → Past highlight → Future fit.',
        ),
        DialogueChoice(
          text:
              'I have three years of experience helping teams improve customer support workflows, including cutting reply times by 25%. I am excited to bring that clarity to your growing team.',
          registerLabel: 'Structured & Impactful',
          feedback:
              'Great! Concise, specific, measurable, and tied directly to the role.',
          whyItWorks:
              'Highlights relevant experience, one concrete result, and forward enthusiasm.',
        ),
        DialogueChoice(
          text: 'Everything is already written on my resume, please read it.',
          registerLabel: 'Defensive',
          feedback: 'Sounds dismissive and misses a key rapport-building moment.',
          whyItWorks:
              'Treat this question as a 30-second spoken highlight reel.',
        ),
      ],
    ),
    CommunicationScenario(
      id: 'comm-polite-followup',
      title: 'Following Up After No Reply',
      context: 'Workplace Email',
      registerTag: 'Warm & Persistent',
      estimatedMinutes: 4,
      situation:
          'You sent an important question four days ago and have not heard back yet.',
      partnerLine:
          'Context: Four business days have passed since your last email.',
      speakerPrompt: 'Which follow-up nudges gently without sounding annoyed?',
      bestChoiceIndex: 0,
      keyPhrases: [
        CommunicationTip(
          phrasePattern: 'I wanted to gently follow up on [topic]...',
          whenToUse: 'Polite opener that avoids passive-aggressive phrasing.',
          exampleLine:
              'I wanted to gently follow up on the design approval from Monday.',
        ),
        CommunicationTip(
          phrasePattern: 'Whenever you have a moment, please let me know [specific ask].',
          whenToUse: 'Makes it effortless for a busy reader to reply.',
          exampleLine:
              'Please let me know if Option A or B works better for your schedule.',
        ),
      ],
      choices: [
        DialogueChoice(
          text:
              'Hi Meera, I wanted to gently follow up on my note from Monday. Could you confirm whether Option A works so we can stay on schedule?',
          registerLabel: 'Courteous & Clear',
          feedback:
              'Polite, specific, and reminds the reader of the exact next decision.',
          whyItWorks:
              'Avoids guilt-tripping phrases like "As per my last email" while keeping momentum.',
        ),
        DialogueChoice(
          text: 'Did you even see my email??? Waiting for reply.',
          registerLabel: 'Impatient',
          feedback: 'Multiple question marks and phrasing feel confrontational.',
          whyItWorks:
              'Assume the recipient is busy rather than ignoring you on purpose.',
        ),
        DialogueChoice(
          text: 'As per my last email, please respond immediately.',
          registerLabel: 'Stiff & Sharp',
          feedback: '"As per my last email" often reads as passive-aggressive.',
          whyItWorks:
              'Restate the specific question briefly so they do not have to scroll.',
        ),
      ],
    ),
    CommunicationScenario(
      id: 'comm-peer-feedback',
      title: 'Giving Warm, Actionable Feedback',
      context: 'Team Discussion',
      registerTag: 'Supportive & Specific',
      estimatedMinutes: 5,
      situation:
          'A colleague asks how their practice presentation went; the opening was great, though the slides had too much text.',
      partnerLine:
          'Colleague: "Hey, thanks for listening! How did my practice run sound?"',
      speakerPrompt: 'Which feedback encourages them and gives a clear fix?',
      bestChoiceIndex: 2,
      keyPhrases: [
        CommunicationTip(
          phrasePattern: 'Your [strength] really worked well...',
          whenToUse: 'Grounds feedback in what should stay.',
          exampleLine: 'Your opening story really grabbed everyone\'s attention.',
        ),
        CommunicationTip(
          phrasePattern: 'One tweak that could make it even stronger is...',
          whenToUse: 'Keeps suggestions constructive and future-focused.',
          exampleLine:
              'One tweak that could help is trimming slide 3 to three bullet points.',
        ),
      ],
      choices: [
        DialogueChoice(
          text: 'It was way too wordy and boring in the middle.',
          registerLabel: 'Overly Harsh',
          feedback: 'Vague and discouraging without offering a concrete fix.',
          whyItWorks:
              'Describe the slide density, not a personal negative label.',
        ),
        DialogueChoice(
          text: 'It was totally fine, nothing to change!',
          registerLabel: 'Unhelpful Praise',
          feedback: 'Feels polite, but misses a chance to help them shine.',
          whyItWorks:
              'Specific encouragement + one actionable suggestion is gold.',
        ),
        DialogueChoice(
          text:
              'Your opening story hooked everyone right away! One tweak that could make it even stronger is trimming slide 3 to three short bullets so people focus on your voice.',
          registerLabel: 'Encouraging & Actionable',
          feedback:
              'Spot on: praises a real strength and suggests one practical improvement.',
          whyItWorks:
              'Specific praise + clear benefit ("so people focus on your voice") lands warmly.',
        ),
      ],
    ),
    CommunicationScenario(
      id: 'comm-own-mistake',
      title: 'Handling a Mistake Professionally',
      context: 'Live Conversation',
      registerTag: 'Accountable & Calm',
      estimatedMinutes: 4,
      situation:
          'You notice you attached last week\'s file in an email you sent 10 minutes ago.',
      partnerLine:
          'Situation: You spotted the wrong attachment before the client replied.',
      speakerPrompt: 'How do you correct the mistake cleanly?',
      bestChoiceIndex: 1,
      keyPhrases: [
        CommunicationTip(
          phrasePattern: 'Apologies for the mix-up—here is the correct [item].',
          whenToUse: 'Takes calm ownership without over-apologizing.',
          exampleLine:
              'Apologies for the mix-up—here is the updated schedule.',
        ),
        CommunicationTip(
          phrasePattern: 'Thank you for your patience; please use this version going forward.',
          whenToUse: 'Confirms which version is final so no confusion remains.',
          exampleLine: 'Please use this v2 file going forward.',
        ),
      ],
      choices: [
        DialogueChoice(
          text: 'Oops haha ignore that!! My bad!!',
          registerLabel: 'Too Informal',
          feedback: 'Too casual for external or professional communication.',
          whyItWorks: 'Keep tone calm and clearly attach the replacement.',
        ),
        DialogueChoice(
          text:
              'Apologies for the mix-up—I attached last week\'s draft earlier. Here is the updated final file; please use this version going forward.',
          registerLabel: 'Calm & Clear',
          feedback:
              'Perfect: owns the slip briefly, supplies the fix immediately, and prevents confusion.',
          whyItWorks:
              'Short accountability + immediate solution keeps credibility intact.',
        ),
        DialogueChoice(
          text: 'The folder was named badly so I sent the wrong one.',
          registerLabel: 'Blame-Shifting',
          feedback: 'Sounds defensive instead of helpful.',
          whyItWorks: 'Focus on delivering the right file promptly.',
        ),
      ],
    ),
  ];
}
