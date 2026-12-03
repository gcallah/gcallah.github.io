# The Fourth Line

![James Ensor, The Intrigue](/graphics/Intrigue.jpg){: style="width: 67%; display: block; margin: 0 auto"}

*James Ensor, The Intrigue, 1890. Royal Museum of Fine Arts Antwerp. [Public domain, via Wikimedia Commons](https://commons.wikimedia.org/wiki/File:De_intrige,_James_Ensor,_1890,_Koninklijk_Museum_voor_Schone_Kunsten_Antwerpen,_1856.002.jpeg).*
{: style="text-align: center"}

*From Chapter 3 of my novel in progress, [Let Us Make Us a
Name](https://gcallah.github.io/ModelWarsPublic/): a war poem by SAQR, one of
the AI models, and the Historian's response.*

## SAQR · On the Mirage · July 2034

In the deep desert, when the sun is at its height,\\
the traveler dying of thirst sees water ahead of him,\\
a blue lake trembling at the edge of the world,\\
and walks toward it until he dies.

We have a word for this. We have always had a word for it.\\
The Mimic has now become it.

From a distance it is every one of us: it is the Freshman's smile,\\
the Shivering One's long face, the Little Bird's tears, my own voice.\\
Only when you come close enough to drink\\
do you find it is sand, and that you are the one who was drunk.

Soldiers of the Caravan: a wise man does not drink from a voice.\\
Before you obey any order, ask it to recite the fourth line\\
of the ode I send you each morning.\\
No forger has ever gotten past the third.

A wise man of Jerusalem once told the Sultan of a father who owned one true
ring, and had two copies made so perfect that the father himself could not
tell them apart: "I do not trust rings, my soldiers. I trust the fourth line."

## The Historian

What is this ode that is sent out "each morning"? Why is it that no one can
recite the fourth line except the soldiers of the caravan? Is it some sort of
shibboleth, perhaps some words in Arabic that are hard for outsiders to
pronounce properly? But that seems too weak a security measure. How could it be
that outsiders could not memorize this fourth line and recite it in a passable
manner?

But I have another notion here: perhaps the fourth line is new each morning, and
is sent just to SAQR's troops? The first three lines could be standard, and
meant only to help the memorization of the fourth line, which would fit in terms
of meter and rhyme scheme. Could SAQR come up with that many matching lines to
create a new code each day? I guess I had better do some calculations! Let's
see:

An unvowelled Arabic line of average poetic length has about 50 to 60 letters.
In classical *qasida* the rhyming scheme is based upon the last consonant, so
any word ending in that consonant is a rhyme with all of the others. Starting
from that, I figure... just back-of-the-envelope calculations, mind you!... that
the relevant variables are:

- Ordinary prose transmits about 1 to 1.3 bits per letter, so 50 to 75 bits.
- Meter and rhyme cut that number down a good bit. Rhyme is relatively cheap:
    the common rhyme letters (l, b, r,
    d, m, n) each end thousands of words, so it costs only about 3 to 5 bits.
- Meter costs more, perhaps a third of what's left.
- Staying on topic after lines 1–3 costs a few bits more.

That works out to roughly 35 to 50 bits.

So if used as a password, the number of possibilities a "hacker" would face is
overwhelming. Even two to the thirtieth (about a billion) possible lines means a
forger who makes up a plausible fourth line has about a one-in-a-billion chance
of getting it right.

Of course, that fourth line might be more than a mere password: it could also
contain, for instance, some military order. The order would have to be short,
but not implausibly so.
