// "Wer spricht zu dir?": seven questions, every answer gives 3 points to one
// voice and 2 to another.

class MystikAntwort {
  const MystikAntwort(this.text, this.erste, this.zweite);
  final String text;

  /// Gets 3 points.
  final String erste;

  /// Gets 2 points.
  final String zweite;
}

class MystikFrage {
  const MystikFrage(this.text, this.antworten);
  final String text;
  final List<MystikAntwort> antworten;
}

const mystikFragen = <MystikFrage>[
  MystikFrage('Wo fühlst du dich dem Heiligen am nächsten?', [
    MystikAntwort(
        'Draußen, zwischen Bäumen und Kräutern', 'hildegard', 'boehme'),
    MystikAntwort('Allein in einem stillen Raum', 'eckhart', 'milarepa'),
    MystikAntwort('Bei Musik, die mich tief berührt', 'rumi', 'rabia'),
    MystikAntwort(
        'Nachts, zwischen Wachen und Träumen', 'swedenborg', 'johannes'),
    MystikAntwort('Überall, wo Menschen beten, egal in welcher Sprache',
        'ramakrishna', 'blavatsky'),
  ]),
  MystikFrage('Was treibt dich gerade an?', [
    MystikAntwort(
        'Ich will lieben, ohne etwas dafür zu wollen', 'rabia', 'teresa'),
    MystikAntwort('Ich will endlich aufwachen', 'gurdjieff', 'steiner'),
    MystikAntwort('Ich will verstehen, was alle Religionen verbindet',
        'blavatsky', 'ramakrishna'),
    MystikAntwort(
        'Ich will etwas Altes hinter mir lassen', 'milarepa', 'eckhart'),
    MystikAntwort(
        'Ich will selbst prüfen, ob es stimmt', 'crowley', 'swedenborg'),
  ]),
  MystikFrage('Was tust du, wenn es schwer wird?', [
    MystikAntwort(
        'Ich halte es aus und warte auf den Morgen', 'johannes', 'rabia'),
    MystikAntwort('Ich packe an und sorge für andere', 'teresa', 'hildegard'),
    MystikAntwort('Ich lasse los, was ich festhalte', 'eckhart', 'rumi'),
    MystikAntwort('Ich arbeite hart an mir', 'milarepa', 'gurdjieff'),
    MystikAntwort('Ich schreibe auf, was geschieht', 'crowley', 'steiner'),
  ]),
  MystikFrage('Wie lernst du am liebsten?', [
    MystikAntwort('Mit klaren Übungen, Tag für Tag', 'steiner', 'crowley'),
    MystikAntwort('Durch Geschichten und Gedichte', 'rumi', 'milarepa'),
    MystikAntwort(
        'Durch Bilder, die von selbst kommen', 'hildegard', 'swedenborg'),
    MystikAntwort(
        'Bei einem Menschen, der mich aufrüttelt', 'gurdjieff', 'ramakrishna'),
    MystikAntwort(
        'Allein, auch gegen den Rat der Klugen', 'boehme', 'blavatsky'),
  ]),
  MystikFrage('Was sagen andere über dich?', [
    MystikAntwort('Du hast ein großes Herz', 'rabia', 'rumi'),
    MystikAntwort('Du stellst unbequeme Fragen', 'blavatsky', 'gurdjieff'),
    MystikAntwort('Du hast beide Füße auf dem Boden', 'teresa', 'boehme'),
    MystikAntwort('Du bist tief und manchmal traurig', 'johannes', 'eckhart'),
    MystikAntwort('Du bist eigen und gehst deinen Weg', 'crowley', 'hildegard'),
  ]),
  MystikFrage('Welches Bild zieht dich an?', [
    MystikAntwort('Eine Burg aus klarem Kristall', 'teresa', 'steiner'),
    MystikAntwort(
        'Eine dunkle Nacht und eine geheime Leiter', 'johannes', 'crowley'),
    MystikAntwort('Ein Boot auf ruhigem Wasser', 'ramakrishna', 'hildegard'),
    MystikAntwort('Licht auf einem alten Zinnteller', 'boehme', 'johannes'),
    MystikAntwort('Eine Stadt, in der Engel wohnen', 'swedenborg', 'blavatsky'),
  ]),
  MystikFrage('Was wünschst du dir am Ende eines Tages?', [
    MystikAntwort(
        'Dass ich einen Moment wirklich da war', 'gurdjieff', 'eckhart'),
    MystikAntwort('Dass ich jemandem genützt habe', 'swedenborg', 'teresa'),
    MystikAntwort(
        'Dass ich wieder ein Stück mehr ich selbst bin', 'boehme', 'rumi'),
    MystikAntwort(
        'Dass ich klar sehe, was wesentlich war', 'steiner', 'milarepa'),
    MystikAntwort('Dass ich in allen dasselbe Licht gesehen habe',
        'ramakrishna', 'rabia'),
  ]),
];
