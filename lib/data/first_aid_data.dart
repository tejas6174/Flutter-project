class FirstAidStep {
  final String instruction;
  final String? warning;

  const FirstAidStep(this.instruction, {this.warning});
}

class FirstAidGuide {
  final String id;
  final String title;
  final String emoji;
  final String summary;
  final String callEmergency; // when to call
  final List<FirstAidStep> steps;
  final String? criticalWarning;

  const FirstAidGuide({
    required this.id,
    required this.title,
    required this.emoji,
    required this.summary,
    required this.callEmergency,
    required this.steps,
    this.criticalWarning,
  });
}

const List<FirstAidGuide> firstAidGuides = [
  FirstAidGuide(
    id: 'cpr',
    title: 'CPR',
    emoji: '🫀',
    summary: 'For an unconscious adult who is not breathing normally.',
    callEmergency: 'Call 112 immediately before starting CPR.',
    criticalWarning: 'Only perform CPR if the person is unresponsive and not breathing normally.',
    steps: [
      FirstAidStep('Check the scene is safe, then tap shoulders firmly and shout "Are you okay?"'),
      FirstAidStep('Call 112 (or ask a bystander to call) and request an AED if available.'),
      FirstAidStep('Lay the person on their back on a firm, flat surface.'),
      FirstAidStep('Place the heel of one hand on the centre of the chest. Place your other hand on top and interlace fingers.'),
      FirstAidStep('Push down hard and fast — at least 5 cm deep, 100–120 compressions per minute. Let the chest fully rise between each compression.'),
      FirstAidStep(
        'After 30 compressions, give 2 rescue breaths: tilt the head back, lift the chin, pinch the nose, seal your mouth over theirs, and blow for 1 second.',
        warning: 'If you are not trained in rescue breaths, do hands-only CPR — continuous compressions without stopping.',
      ),
      FirstAidStep('Continue cycles of 30 compressions + 2 breaths until an AED arrives, the person starts breathing, or emergency services take over.'),
    ],
  ),

  FirstAidGuide(
    id: 'choking',
    title: 'Choking',
    emoji: '🫁',
    summary: 'For a conscious adult or child (over 1 year) who cannot cough, speak, or breathe.',
    callEmergency: 'Call 112 if the blockage is not cleared quickly.',
    steps: [
      FirstAidStep('Ask "Are you choking?" — if they can cough forcefully, encourage them to keep coughing.'),
      FirstAidStep('If coughing is ineffective, lean the person forward and give up to 5 firm back blows between the shoulder blades with the heel of your hand.'),
      FirstAidStep('Check the mouth after each blow — remove any visible obstruction with your fingers.'),
      FirstAidStep('If back blows fail, perform up to 5 abdominal thrusts: stand behind them, make a fist just above the navel, grasp it with your other hand, and pull sharply inward and upward.'),
      FirstAidStep('Alternate 5 back blows and 5 abdominal thrusts until the blockage clears or the person loses consciousness.'),
      FirstAidStep(
        'If they become unconscious, lower them gently to the floor and begin CPR immediately.',
        warning: 'Do NOT use abdominal thrusts on infants under 1 year or on pregnant people — use back blows and chest thrusts instead.',
      ),
    ],
  ),

  FirstAidGuide(
    id: 'burns',
    title: 'Burns',
    emoji: '🔥',
    summary: 'For thermal burns from heat, steam, or hot liquids.',
    callEmergency: 'Call 112 for large, deep, or facial burns, or if caused by chemicals/electricity.',
    criticalWarning: 'Never use ice, butter, toothpaste, or any home remedy on a burn.',
    steps: [
      FirstAidStep('Remove the person from the source of heat. Ensure safety — do not put yourself at risk.'),
      FirstAidStep('Cool the burn under cool (not cold) running water for at least 20 minutes.'),
      FirstAidStep(
        'Remove watches, rings, or tight clothing near the burn — but do NOT remove anything stuck to the skin.',
        warning: 'Do not apply ice or iced water — it causes further tissue damage.',
      ),
      FirstAidStep('Cover the burn loosely with cling film lengthways, or a clean non-fluffy material. Do not wrap tightly.'),
      FirstAidStep('Keep the person warm to prevent shock — cool water on a large burn can drop body temperature.'),
      FirstAidStep('For suspected chemical burns, brush off dry chemicals, then irrigate with water for 20+ minutes. Remove contaminated clothing carefully.'),
    ],
  ),

  FirstAidGuide(
    id: 'bleeding',
    title: 'Severe Bleeding',
    emoji: '🩸',
    summary: 'For deep wounds or bleeding that does not stop with light pressure.',
    callEmergency: 'Call 112 for any severe, uncontrolled bleeding.',
    steps: [
      FirstAidStep('Apply firm, direct pressure to the wound with a clean cloth or bandage. Use your hands if nothing else is available.'),
      FirstAidStep('Maintain continuous, firm pressure — do not lift the cloth to check; add more material on top if it soaks through.'),
      FirstAidStep('If an object is embedded in the wound, do NOT remove it. Apply pressure around the object, not on it.'),
      FirstAidStep('Raise the injured limb above the level of the heart, if possible, to slow blood flow.'),
      FirstAidStep('Secure the dressing with a bandage once bleeding slows. Keep the person warm and lying down.'),
      FirstAidStep(
        'Monitor for signs of shock: pale/cold/clammy skin, rapid breathing, confusion, loss of consciousness.',
        warning: 'Do not apply a tourniquet unless trained and only for life-threatening limb bleeding.',
      ),
    ],
  ),

  FirstAidGuide(
    id: 'fracture',
    title: 'Fractures',
    emoji: '🦴',
    summary: 'For suspected broken bones after impact, fall, or crush injury.',
    callEmergency: 'Call 112 for open fractures, spinal injury, large bone breaks, or if the person cannot move.',
    steps: [
      FirstAidStep('Keep the injured area as still as possible. Do not try to straighten or realign the bone.'),
      FirstAidStep('Immobilise the area by supporting it in the position found — use your hands or a makeshift splint (rolled newspaper, cushion).'),
      FirstAidStep(
        'For an open fracture (bone visible through skin), cover loosely with a clean dressing. Do not press on the bone.',
        warning: 'Never attempt to push a protruding bone back in.',
      ),
      FirstAidStep('Apply an ice pack wrapped in cloth to reduce swelling — never directly on skin.'),
      FirstAidStep('Elevate the limb gently if possible and do not allow the person to eat or drink (surgery may be needed).'),
    ],
  ),

  FirstAidGuide(
    id: 'stroke',
    title: 'Stroke',
    emoji: '🧠',
    summary: 'Use the FAST test to recognise a stroke. Every minute counts.',
    callEmergency: 'Call 112 immediately — stroke is a medical emergency. Note the exact time symptoms started.',
    criticalWarning: 'Do NOT give food, water, or medication — the person may have difficulty swallowing.',
    steps: [
      FirstAidStep('FACE — Ask them to smile. Does one side of the face droop?'),
      FirstAidStep('ARMS — Ask them to raise both arms. Does one drift downward?'),
      FirstAidStep('SPEECH — Ask them to repeat a simple phrase. Is speech slurred or strange?'),
      FirstAidStep('TIME — If any sign is present, call 112 immediately and note the time symptoms began.'),
      FirstAidStep('Keep the person calm and still. Lay them down with head and shoulders slightly raised.'),
      FirstAidStep('Loosen any tight clothing around the neck. Cover with a blanket to keep warm.'),
      FirstAidStep('If unconscious and breathing, place in the recovery position. If not breathing, begin CPR.'),
    ],
  ),

  FirstAidGuide(
    id: 'anaphylaxis',
    title: 'Anaphylaxis',
    emoji: '⚠️',
    summary: 'Severe allergic reaction with breathing difficulty, swelling, or collapse.',
    callEmergency: 'Call 112 immediately. This is life-threatening.',
    criticalWarning: 'Anaphylaxis can kill in minutes — use an epinephrine auto-injector (EpiPen) if available and call 112 without delay.',
    steps: [
      FirstAidStep('Identify symptoms: swelling of face/throat, hives, difficulty breathing, rapid pulse, dizziness, or collapse.'),
      FirstAidStep('Call 112 immediately.'),
      FirstAidStep('If the person has a prescribed epinephrine auto-injector (EpiPen), help them use it immediately — or use it yourself if trained.'),
      FirstAidStep('Lay the person flat with legs raised, unless they have breathing difficulty — in that case, let them sit upright.'),
      FirstAidStep('A second epinephrine dose can be given after 5–15 minutes if symptoms do not improve and emergency help has not arrived.'),
      FirstAidStep('If the person stops breathing, begin CPR.'),
      FirstAidStep('Even if symptoms improve after epinephrine, the person must go to hospital — reactions can return.'),
    ],
  ),
];