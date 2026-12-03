# Using Claude to Improve My Post System

![Spot robot Royal Air Force, by Senior Airman John Ennis](/graphics/SpotRobotRoyalAirForce.jpg){: style="width: 67%; display: block; margin: 0 auto"}

*Spot robot Royal Air Force, by Senior Airman John Ennis. [Public domain, via Wikimedia Commons](https://commons.wikimedia.org/wiki/File:Spot_robot_Royal_Air_Force.jpg).*
{: style="text-align: center; margin-top: -1rem"}

What I wanted was to be able to jot down some text with voice dictation on my
iPad or iPhone, so I can use Wispr Flow there. since I like my post to have
images, I wanted to be able to either drop one in the Graphics folder, or tell
Claude to search the Internet for an appropriate image without me having to fuss
with the mechanical details.  so I gave Claude an instruction that anywhere in
my text it sees "[IMAGE OF...]"  it should look in the Graphics folder for an
image fitting the description. If there isn't one there, it should search the
Internet and find one.

Then I asked for a preview where Claude would pop up what the post looks like
and allow me to say "yes" if I want published, or "no" if I see problems. If I
do answer "no" I will get a prompt from Claude asking me to describe the
problems.

And I asked for all of this to be stored in shell scripts, and for there to be a
target in my local makefile that uses them.

The upshot of all this is that I can throw some text and a brief description of
an image I want in my \_drafts folder, then run `make post` and... voila!
