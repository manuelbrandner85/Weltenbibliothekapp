// What moves each archetype, what it is good at, and a step for today.

class ArchetypeText {
  const ArchetypeText(this.drive, this.strength, this.step, this.chips);

  final String drive;
  final String strength;
  final String step;
  final List<String> chips;
}

const archetypeTexts = {
  'Der Unschuldige': ArchetypeText(
    'Du willst an das Gute glauben und dich sicher fühlen. Einfach und ehrlich ist dir am liebsten.',
    'Du gibst anderen Hoffnung und vertraust auch nach einer Enttäuschung wieder.',
    'Sag jemandem, was du an ihm gut findest.',
    ['Hoffnung', 'Vertrauen', 'Ehrlichkeit'],
  ),
  'Der Weise': ArchetypeText(
    'Du willst verstehen, wie etwas wirklich ist. Eine gute Frage lässt dich nicht los.',
    'Du denkst klar und erkennst Zusammenhänge. Andere fragen dich gern um Rat.',
    'Schlag eine Sache nach, die du schon lange wissen willst.',
    ['Klarheit', 'Wissen', 'Wahrheit'],
  ),
  'Der Entdecker': ArchetypeText(
    'Du brauchst Freiheit und neue Eindrücke. Du willst deinen eigenen Weg finden.',
    'Du traust dich an Unbekanntes und findest Wege, die andere nicht sehen.',
    'Geh eine Straße entlang, in der du noch nie warst.',
    ['Freiheit', 'Neugier', 'Mut'],
  ),
  'Der Rebell': ArchetypeText(
    'Du willst ändern, was nicht gerecht ist. Nur weil etwas immer so war, muss es nicht so bleiben.',
    'Du sagst laut, was andere nur denken, und bringst etwas in Bewegung.',
    'Sprich eine Sache, die dich stört, ruhig und offen an.',
    ['Wandel', 'Mut', 'Gerechtigkeit'],
  ),
  'Der Magier': ArchetypeText(
    'Du willst aus Ideen etwas machen, das man anfassen kann.',
    'Du siehst Möglichkeiten, wo andere nur Grenzen sehen, und findest den Weg dorthin.',
    'Nimm eine Idee und mach heute den ersten kleinen Schritt.',
    ['Ideen', 'Vorstellung', 'Umsetzen'],
  ),
  'Der Held': ArchetypeText(
    'Du willst Aufgaben meistern und spüren, dass du es kannst.',
    'Du bleibst dran, auch wenn es schwer wird. Andere fassen durch dich Mut.',
    'Erledige die Aufgabe zuerst, die du am längsten vor dir herschiebst.',
    ['Mut', 'Ausdauer', 'Stärke'],
  ),
  'Der Liebende': ArchetypeText(
    'Du suchst Nähe und echte Verbindung. Menschen sind dir wichtiger als Dinge.',
    'Du bist ganz da, wenn du mit jemandem zusammen bist. Das spüren andere.',
    'Ruf jemanden an, den du gernhast, einfach so.',
    ['Nähe', 'Wärme', 'Verbindung'],
  ),
  'Der Narr': ArchetypeText(
    'Du willst das Leben genießen, und zwar jetzt.',
    'Du bringst andere zum Lachen und machst Schweres leichter.',
    'Tu heute zehn Minuten etwas, das nur Spaß macht.',
    ['Freude', 'Humor', 'Leichtigkeit'],
  ),
  'Der Jedermann': ArchetypeText(
    'Du willst dazugehören und mit anderen auf Augenhöhe leben.',
    'Du hörst zu, urteilst nicht vorschnell und gibst anderen das Gefühl, willkommen zu sein.',
    'Setz dich heute zu jemandem und frag, wie es ihm geht.',
    ['Gemeinschaft', 'Ehrlichkeit', 'Bodenhaftung'],
  ),
  'Der Fürsorger': ArchetypeText(
    'Du willst helfen und für andere da sein.',
    'Du merkst oft früh, was jemand braucht, und packst mit an.',
    'Frag dich einmal am Tag: Was brauche ich selbst?',
    ['Mitgefühl', 'Fürsorge', 'Schutz'],
  ),
  'Der Herrscher': ArchetypeText(
    'Du willst Ordnung schaffen und Verantwortung übernehmen.',
    'Du behältst den Überblick. Wenn es drunter und drüber geht, verlassen sich andere auf dich.',
    'Gib heute eine Aufgabe ab und lass sie den anderen auf seine Art machen.',
    ['Führung', 'Ordnung', 'Verlass'],
  ),
  'Der Schöpfer': ArchetypeText(
    'Du willst etwas Eigenes schaffen, das bleibt.',
    'Du machst aus wenig etwas Schönes und hast einen eigenen Blick.',
    'Fang heute etwas an, das nicht perfekt werden muss.',
    ['Ideen', 'Eigenes', 'Gestalten'],
  ),
};
