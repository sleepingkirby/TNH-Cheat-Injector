#!/bin/bash
v='2.93'
rpaurl='https://raw.githubusercontent.com/Shizmob/rpatool/master/rpatool'

clear

NC='\033[0m'
# Regular Colors
Black='\033[0;30m'        # Black
Red='\033[0;31m'          # Red
Green='\033[0;32m'        # Green
Yellow='\033[0;33m'       # Yellow
Blue='\033[0;34m'         # Blue
Purple='\033[0;35m'       # Purple
Cyan='\033[0;36m'         # Cyan
White='\033[0;37m'        # White

# Bold
BBlack='\033[1;30m'       # Black
BRed='\033[1;31m'         # Red
BGreen='\033[1;32m'       # Green
BYellow='\033[1;33m'      # Yellow
BBlue='\033[1;34m'        # Blue
BPurple='\033[1;35m'      # Purple
BCyan='\033[1;36m'        # Cyan

cols=`tput cols`
line=`printf '#%.0s' $(seq 1 $cols)`

bkupIFS=$IFS
IFS=$'\n'

echo -e $BGreen$line"\n\n"
echo -e "The Null Hypothesis Cheat Injector\n" 
echo -e "   Vesrion: ${v}"
echo -e "   by Sleepingkirby"
echo -e "   Inspired/based on RL Cheat Injector by SLDR @ F95zone.com"
echo -e $line$NC"\n\n"

curpath=`pwd`

  if [[ `basename $curpath` != "game" || `echo $curpath|grep -ic 'nullhypothesis'` -lt 1 ]]
  then
  echo -e "$BRed This script is in the wrong path. Please make sure it's in \"TheNullHypothesis<version>/game/\" folder $NC"
  exit 1
  fi

echo -e "$BGreen Checking if modification has already been done...$NC"

  if [[ -f ./interfaces/main.rpy.orig || -f ./interfaces/phone.rpy.orig ]]
  then
  echo -e "${BRed}\n\nBackup files found. This probably means it was already patched. No need to further action. Exitting...$NC"
  exit 1
  fi
echo -e "$BGreen No backup's found. Safe to progress.\n$NC"
echo -e "$BGreen Checking to make sure requirements are met. \n\n$NC"

perlP=`which perl`

  if [[ $perlP == "" ]]
  then
  echo $perlP
  echo -e "$BRed Perl was not found. This script requires perl.$NC"
  exit 1
  fi


  if [[ ! -f ./interfaces/main.rpy ]]
  then
  echo -e "${BRed}\n\nFiles to be editted not found. Is it still in the core.rpa?\n\n$NC"
    if [[ -f ./core.rpa && ! -f ./rpatool ]]
    then
    echo -e "$BRed Rpatool missing. Downloading$NC"
    wget $rpaurl
    chmod 755 ./rpatool
    fi
  echo -e "$BRed Extracting core.rpa and game.rpa...$NC"
  ./rpatool -x ./core.rpa
  ./rpatool -x ./game.rpa
  wait
  fi


#============= config.rpy =========
#fn='./scripts/base/config.rpy'
fn='../renpy/common/00console.rpy'
cp $fn $fn.orig
perl -i -pe 's/config\.console = False/config.console = True/' $fn

echo -e "${BGreen}${fn} patched$NC"

#=========== ./scripts/interfaces/phone.rpy (as of 0.5a, this was moved from the phone to the menu. So this is no longer needed and has been moved to Player_menu.rpy (below)
#fn='./scripts/interfaces/phone.rpy'
#cp $fn $fn.orig
#
#
##turns text in phone for both love and trust into textbuttons
#perl -0777 -i -pe 's/ {2,}text f"\{current_phone_Character.(?P<lt>love|trust)\}"(?P<pos> anchor \([0-9.]+, [0-9.]+\) pos \(0.[0-9]+, 0.[0-9]+\)):[\n\r]+        size (?P<size>[0-9]+)/    textbutton "\{size=$+{size}\}" \+ f"{current_phone_Character.$+{lt}}" $+{pos}:\r\n        action SetVariable("current_phone_Character.$+{lt}", current_phone_Character.$+{lt} + 100)/mg' $fn
#
##turn emotion icons into buttons to turn off said status
#perl -0777 -i -pe 's/ {2,}add At\("images\/interface\/phone\/humhum_status_angry\.webp", interface\)/        imagebutton idle "images\/interface\/phone\/humhum_status_angry.webp" action SetDict(current_phone_Character.status, "mad", 0)/mg' $fn
#perl -0777 -i -pe 's/ {2,}add At\("images\/interface\/phone\/humhum_status_nympho.webp", interface\)/        imagebutton:\n            idle "images\/interface\/phone\/humhum_status_nympho.webp"\n            action [\n                SetDict(current_phone_Character.status, "nympho", 0),\n                SetDict(current_phone_Character.status, "horny", 0)]/mg' $fn
#perl -0777 -i -pe 's/ {2,}add At\(f"images\/interface\/phone\/humhum_status_\{status\}.webp", interface\)/            imagebutton idle f"images\/interface\/phone\/humhum_status_{status}.webp" action SetDict(current_phone_Character.status, status, 0)/mg' $fn
#
##adding cheatV#.# to top of phone because some people keep insisting they're not using the cheat when they obviously are.
#perl -0777 -i -pe 's/add At\("images\/interface\/phone\/signal\.webp", interface\)/text "{b}Cheat V'$v'{\/b}" anchor (0.5, 0.5) pos (0.3905, 0.07)\n            add At("images\/interface\/phone\/signal.webp", interface)/mg' $fn
#
#echo -e "${BGreen}${fn} patched$NC"

#old =========== ./core/mechanics/utilities.rpy
#=========== ./core/utilities/utilities.rpy
fn='./core/utilities/utilities.rpy'
cp $fn $fn.orig

# setup for removing cheating flags
patt='(?P<tabs> *)init -1:'
repl='init python:\n    def removeCheating(C) -> None:\n        C.remove_trait("cheated_on_flirting")\n        C.remove_trait("cheated_on_flirting_in_public")\n        C.remove_trait("cheated_on_date")\n        C.remove_trait("cheated_on_relationship")\n        C.History.remove("cheated_on_flirting")\n        C.History.remove("cheated_on_flirting_in_public")\n        C.History.remove("cheated_on_date")\n        C.History.remove("cheated_on_relationship")\n        if "permanent" in C.History.trackers and "cheated_on_flirting_in_public" in C.History.trackers["permanent"]:\n            del C.History.trackers["permanent"]["cheated_on_flirting_in_public"]\n        if "permanent" in C.History.trackers and "cheated_on_date" in C.History.trackers["permanent"]:\n            del C.History.trackers["permanent"]["cheated_on_date"]\n        if "permanent" in C.History.trackers and "cheated_on_relationship" in C.History.trackers["permanent"]:\n            del C.History.trackers["permanent"]["cheated_on_relationship"]\n\n        for other_C in GameState.ALL_COMPANIONS:\n            if hasattr(other_C, "tag"):\n                Player.History.remove(f"cheated_on_{C.tag}_with_{other_C.tag}_flirting_in_public")\n                Player.History.remove(f"cheated_on_{C.tag}_with_{other_C.tag}_date")\n                Player.History.remove(f"cheated_on_{C.tag}_with_{other_C.tag}_relationship")\n                if "permanent" in Player.History.trackers and f"cheated_on_{C.tag}_with_{other_C.tag}_flirting_in_public" in Player.History.trackers["permanent"]:\n                   del Player.History.permanent[f"cheated_on_{C.tag}_with_{other_C.tag}_flirting_in_public"]\n                if "permanent" in Player.History.trackers and f"cheated_on_{C.tag}_with_{other_C.tag}_date" in Player.History.trackers["permanent"]:\n                   del Player.History.trackers["permanent"][f"cheated_on_{C.tag}_with_{other_C.tag}_date"]\n                if "permanent" in Player.History.trackers and f"cheated_on_{C.tag}_with_{other_C.tag}_relationship" in Player.History.trackers["permanent"]:\n                   del Player.History.permanent[f"cheated_on_{C.tag}_with_{other_C.tag}_relationship"]\n        return\n\n$+{tabs}init -1:'

perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn

# This may not be needed anymore. ability points is now backto being a variable. Granted, in a different place
#patt='(?P<tabs> +)def unique(original:'
#repl='$+{tabs}def addAbilityPoints(p):\r\n        if not hasattr(Player, "ability_points"):\r\n            Player.ability_points = 0\r\n        if p > 0:\r\n            Player.ability_points += p\r\n\r\n$+{tabs}def unique(original:'
#
#perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn

echo -e "${BGreen}${fn} patched$NC"

# There's now (as of v0.8c) a history check for "bought_skill_point" So, rather than implementing my own points, I'm just going to hook into that.
#=========== ./core/definitions/player.rpy
#./core/definitions/player.rpy:106:                    points -= all_abilities[ability]["cost"] 
#fn='./scripts/base/player.rpy'
#fn='./core/definitions/player.rpy'
#cp $fn $fn.orig
#
##            points += self.History.check("bought_skill_point")
#patt='(?P<tabs> +)points -= all_abilities\[ability\]\["cost"\]'
#repl='$+{tabs}points -= all_abilities[ability]["cost"]\r\n\r\n            if hasattr(self, "ability_points"):\r\n                points += self.ability_points'
#
#perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn
#
#echo -e "${BGreen}${fn} patched$NC"

#old=========== ./interfaces/Player_menu/inventory.rpy
#===========./interfaces/menu/inventory.rpy
fn='./interfaces/menu/inventory.rpy'
cp $fn $fn.orig

#./menu/inventory.rpy:232:    text "$[Player.cash]" anchor (1.0, 0.5) pos (0.9265, 0.905):
#turns text cash number into textbutton
patt='    text "\$\[Player\.cash\]" (?P<pos>anchor \([0-9.]+, [0-9.]+\) pos \([0-9.]+, [0-9.]+\)):[\n]+        size (?P<size>[0-9]+)'
repl='    textbutton "{size=$+{size}}" + "\$[Player.cash]" $+{pos}:\n        action SetVariable("Player.cash", int(Player.cash) + int(50000))'

perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn
echo -e "${BGreen}${fn} patched$NC"


# old =========== ./interfaces/Player_menu/skills.rpy
#=========== ./interfaces/menu/skills.rpy'
fn='./interfaces/menu/skills.rpy'
cp $fn $fn.orig

#turns text for ability points into text button
#note: as of 0.6a, ability_points was renamed to skill_points and how it works has completely changed. skill_points is NOT a variable/value, but a functional calculation of player levels
#chaning the button to call a custom function that checks to make sure ability_points exists, if not create it, then add.
#this also depends on a re-write of the function skill_points in "./scripts/base/player.rpy"
#additional note: as of 0.8cbeta, this was changed again. Skill points is once again a variable, granted a different variable named self.History.check("bought_skill_point")
#this means that addAbilityPoints() will probably no longer be needed
patt='    text "\[Player.skill_points\]" (?P<pos>anchor \([0-9.]+, [0-9.]+\) pos \([0-9.]+, [0-9.]+\)):[\n]+        font "(?P<font>[a-zA-Z_]+\.[a-zA-Z]{3,6})"[ \n]+        size (?P<size>[0-9]+)'
repl='    textbutton "{size=$+{size}}{font=$+{font}}" + "[Player.skill_points]" $+{pos}:\n        action Function(Player.History.update, "bought_skill_point")'

perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn

#allows for draggable player xp bar
patt='value \(Player\.XP - Player\.XP_goal \/ 1\.75\) range \(Player\.XP_goal - Player\.XP_goal \/ 1\.75\)'
repl='value FieldValue(Player, "XP", Player.XP_goal) range (Player.XP_goal)'

perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn


#allows for draggable player xp bar for level 1
patt='value Player\.XP range Player\.XP_goal'
repl='value FieldValue(Player, "XP", Player.XP_goal) range(Player.XP_goal)'

perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn

#Points will add "studied" or "trained" to player history
#    text "Points" anchor (0.5, 0.5) pos (0.226, 0.306):
#        size 26
# ^^^^^ old ^^^^

#    text "Points" anchor (0.5, 0.5) pos (0.226, 0.306) size 26

patt='    text "Points" (?P<pos>anchor \([0-9.]+, [0-9.]+\) pos \([0-9.]+, [0-9.]+\)) size (?P<size>[0-9]+)'
#repl='    textbutton "{size=$+{size}}" + "Points" $+{pos}:\n        action Function(Player.History.update, "trained" if skills_leaderboard_type == "combat" else "studied")'
repl='    textbutton "{size=$+{size}}" + "Points" $+{pos}:\n        action Function(Player.History.update, "trained" if leaderboard == "combat" else "studied")'
perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn

echo -e "${BGreen}${fn} patched$NC"


#old =========== ./interfaces/Player_menu/relationships.rpy 
#============ ./interfaces/menu/relationships.rpy'
fn='./interfaces/menu/relationships.rpy'
cp $fn $fn.orig

#turns text for both love and trust into textbuttons
#                action SetField(Entry, flavor, getattr(Entry, flavor) + 100)

patt='(?P<ws> +)action NullAction\(\)[\n\r\t ]+tooltip describe_approval_owed\(Entry, flavor\)'
repl='$+{ws}action SetField(Entry, flavor, getattr(Entry, flavor) + 100)\n$+{ws}tooltip describe_approval_owed(Entry, flavor)'

perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn

#turn emotion icons into buttons to turn off said status
#this was unified into a single function. Good programming on ronchon's part but might be overkill.
#patt='(?P<tabs1> +)add (?P<f>f?)"images\/interface\/Player_menu\/relationships_(?P<status>mad|horny|nympho|\[status\])\.webp" zoom high_resolution_interface_adjustment'
#repl='$+{tabs1}imagebutton idle $+{f}"images\/interface\/Player_menu\/relationships_$+{status}.webp":\r\n$+{tabs1}    at transform:\r\n$+{tabs1}        zoom high_resolution_interface_adjustment\r\n$+{tabs1}    action SetDict(relationships_Entry.status, $+{f}"$+{status}", 0)'
#
#perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn

#was (v0.9b) screen relationships_status(status, **properties):
#now (v0.9c) screen relationships_status(status, anchor = (0.0, 0.0), pos = (0.0, 0.0), text_size = 16, text_color = "#000000"):
#I swear to god they've hired a dev who charges by the hour or something. Rewriting all this doesn't make the code run faster or any clearer (or, at least, it shouldn't according to all the python evangelists)
#Either way, I now have to explicitly add the char param in there. This is going to break a fair amount of mods too.
#screen relationships_status(status, 
patt='screen relationships_status\(status, '
repl='screen relationships_status(status, char=None, '
perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn



#        text "[status.upper()]" anchor (0.5, 0.5) pos (0.5, 0.85):
#            size text_size
#
#            color text_color


#setting the relationships_status() function to insert the text as a text button to turn off mood statuses
patt='(?P<t1> +)text "\[status.upper\(\)\]" anchor \(0\.5, 0\.5\) pos \(0\.5, 0\.85\):[\n]+(?P<t2> +)size text_size(?P<br>[\n ]+)color text_color'
repl='$+{t1}textbutton "{size=[text_size]}{color=[text_color]}" + "[status.upper()]" anchor (0.5, 0.5) pos (0.5, 0.85):\n$+{t2}action SetDict(char._status, status, 0)'
perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn


#removed as of v0.9c stable
#adding the character into the relationships_status() call
#patt='(?P<t1> {2,})use relationships_status\([\n]+(?P<t2> {2,})(?P<status>[a-zA-Z"]+),[\n]+'
#repl='$+{t1}use relationships_status(\n$+{t2}$+{status},\n$+{t2}char = Entry,\n'
#perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn
#
##adding button that allows for removal of cheating
##        text "RELATIONSHIP STATUS" anchor (0.0, 0.5) pos (0.495, 0.297):
##text label style "relationship_label_text" size (text_size - 4)
#patt='        text "RELATIONSHIP STATUS" anchor \(0\.0, 0\.5\) pos \((?P<posX>[0-9.]+), (?P<posY>[0-9.]+)\):[\n]+            font "agency_fb\.ttf"[\n]+[\n]+            size 28'
#repl='        textbutton "{size=28}{font=agency_fb.ttf} RELATIONSHIP STATUS" anchor (0.0, 0.5) pos ($+{posX}, $+{posY}):\n            action Function(removeCheating, Entry)'
#perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn


#friendship is the best thing ever! (allows for clicking on friendship to increase it by 50)
#                        add "images/interface/full/photos/[C].webp" align (0.5, 0.5) zoom 0.13
#as of 0.8cbeta:
#                        add "images/interfaces/full/photos/[C].webp" align (0.5, 0.5) zoom 0.13
#as of 0.9aBeta:
#                        add "characters/[C]/images/photo.webp" align (0.5, 0.5) zoom 0.13
#as of 0.9b:
#                        add "characters/[C.tag]/images/photo.webp" align (0.5, 0.5) zoom 0.13
#also, the friendship system was re-rewritten so that all friendships are put under the all_Frienships global variable
#Ex. all_Friendships["JeanGrey_Rogue"]._score has the actual score, but also the different levels.
patt='(?P<tabs> +)add "characters\/\[C\.tag\]\/images\/photo\.webp" align (?P<align>\([0-9., ]+\)) zoom (?P<zoom>0\.[0-9]+)'
#repl='$+{tabs}imagebutton idle f"characters\/{C\.tag}\/images\/photo.webp" align $+{align}:\n$+{tabs}    at transform:\n$+{tabs}        zoom 0.13\n$+{tabs}    action SetDict(relationships_Entry.friendship, f"{C}", relationships_Entry.friendship[C] + 50)'
#repl='$+{tabs}imagebutton idle f"characters\/{C.tag}\/images\/photo.webp" align $+{align}:\n$+{tabs}    at transform:\n$+{tabs}        zoom 0.13\n$+{tabs}    action SetField(all_Friendships[_create_friendship_key(Entry, C)], "_score", all_Friendships[_create_friendship_key(Entry, C)]._score + 50)'
repl='$+{tabs}imagebutton idle f"characters\/{C.tag}\/images\/photo.webp" align $+{align}:\n$+{tabs}    at transform:\n$+{tabs}        zoom 0.13\n$+{tabs}    action SetField(all_Friendships[create_friendship_key(Entry, C)], "_score", all_Friendships[create_friendship_key(Entry, C)]._score + 50)'


perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn

echo -e "${BGreen}${fn} patched$NC"

#As of v0.9c, they run some of these functions in pure python files. And the functions in these python file daisy chain its imports. Why? Supposed organization (but, you know, that's what classes and libraries are for). It's only good if you know what you're doing. If you don't you can easily start to do circular dependencies. Which there is code in there to run excpetions to prevent instead of, you know, not writing ciruclar dependencies.
#anyways, now I have to get the code to include _create_friendship_key by modding 2 import files python files so the game has said functionality.
fn='./core/friendships/__init__.py'
cp $fn $fn.orig

#and as of post v0.9c-beta, _create_friendship_key() is now create_friendship_key()
patt='from \.mechanics import \('
repl='from .mechanics import (\n    create_friendship_key,'
perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn

echo -e "${BGreen}${fn} patched$NC"


fn='./definitions/core.rpy'
cp $fn $fn.orig

patt='(?P<tabs> *)from core\.friendships import \('
repl='$+{tabs}from core.friendships import (\n$+{tabs}    create_friendship_key,'

perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn
echo -e "${BGreen}${fn} patched$NC"



#=========== ./scripts/interfaces/sex.rpy
#fn='./scripts/interfaces/sex.rpy'
fn='./interfaces/sex.rpy'
cp $fn $fn.orig

#sets text stamina into textbutton
patt='        text "\[Player.stamina\]" (?P<pos>anchor \([0-9.]+, [0-9.]+\) pos \([0-9.]+, [0-9.]+\)):[ \n]+            size (?P<size>[0-9]+)'
repl='        textbutton "{size=$+{size}}" + "[Player.stamina]" $+{pos}:\n            action SetVariable("Player.stamina", Player.max_stamina + Player.stamina)'

perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn


#patt='        text "\[Character.stamina\]" (?P<pos>anchor \([0-9.]+, [0-9.]+\) pos \([0-9.]+, [0-9.]+\)):[ \r\n]+            size (?P<size>[0-9]+)'
#repl='        textbutton "{size=$+{size}}" + "[Character.stamina]" $+{pos}:\n            action SetVariable("focused_Character.stamina", focused_Character.max_stamina + Character.stamina)'
#perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn


#sets player desire values into field values, aka, interactable sliding bars
#was         value Player.desire range 1\.0
#now         bar value player_desire range 1.0 anchor (0.5, 0.0) pos (0.94, 0.037) xysize interfaces.sex.bar_size:
#why? Who the fuck knows? Let's assign a variable to another variable. That makes things cleaner /s
patt='value player_desire range 1\.0'
repl='value FieldValue(Player, "desire", range=1.0, step=0.1)'
perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn
#value Character.desires["orgasm"] range 1.0 

#character desire was redesigned in 0.6b. The bar was split into 2. One at below 1.0 and one at and above 1.0
#And these two bars are rejoined in 0.9c.

#patt='value character_desire range 1\.0'
#repl='value DictValue(Character.desires, "orgasm", range=1.0, step=0.1)'
#perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn

patt='value desire range 1\.0'
repl='value DictValue(Character.desires, "orgasm", range=1.0, step=0.1)'
perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn
echo -e "${BGreen}${fn} patched$NC"

#=========== ./core/characters/approval.py
# old fn='./core/mechanics/approval.rpy'
fn='./core/characters/approval.py'
cp $fn $fn.orig

# This was changed. RonChon has given the game the option to whether or not or not to cap the stats per season.
# The below is just for per season.
#patt='[0-9]{3,},'
#repl='99999,'
#
#perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn
#
#patt=', [0-9]{3,}\)'
#repl=', 99999)'
#perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn

##breaks approval limit
#patt='max_stat = max_stats\[season - 1\] if persistent\.stat_caps else 1000'
#repl='max_stat = max_stats[season - 1] if persistent.stat_caps else 99999'

#0.9c-beta-31    max_stat = MAX_STATS[store.season] if store.persistent.stat_caps else MAX_STATS[Season.Summer]
#0.9c-stable MAX_STATS[store.season] if store.persistent.stat_caps else MAX_STATS[Season.Summer]
patt='MAX_STATS\[store.season\] if store\.persistent\.stat_caps else .+'
repl='MAX_STATS[store.season] if store.persistent\.stat_caps else 999999'

perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn
echo -e "${BGreen}${fn} patched$NC"

#=========== allowing sex in public. Props to RonChon. 2 Checks in place to prevent this.
# Did I do this because darkstel couldn't get over himself? Yep. Is it a bit immature? Yep. Do I feel ashamed? Nope. If you don't want code to change, don't poke a programmer.
#=========== ./core/mechanics/sex/request.rpy
#fn='./core/mechanics/sex/request.rpy'
#cp $fn $fn.orig
#
##skips bedroom check for place to have sex
##        elif (Player.location not in Bedrooms and "bg_shower" not in Player.location) or Present - {Character}:
##        elif (Player.location not in Bedrooms and "Shower" not in Player.location) or get_present_Characters(Player.location) - {Character}:
#
#patt='\(Player\.location not in Bedrooms and "Shower" not in Player\.location\) or get_present_Characters\(Player\.location\) - \{Character\}'
#repl='False'
#perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn
#
#echo -e "${BGreen}${fn} patched$NC"
#
##fn='./scripts/interfaces/interactions.rpy'
#fn='./interfaces/interactions.rpy'
#cp $fn $fn.orig
#
##skips bedroom checks and number of people checks for place to have sex GUI
##                    if check_approval(Character, threshold = "hookup") and len(get_visible_Characters(Player.location)) == 1 and Player.location in {Character.home, Player.home} and not get_visible_Characters(Player.location.replace("Room", "Shower")):
#patt='if check_approval\(Character, threshold = "hookup"\) and len\(get_visible_Characters\(Player\.location\)\) == 1 and Player\.location in {Character\.home, Player\.home} and not get_visible_Characters\(Player\.location\.replace\("Room", "Shower"\)\):'
#repl='if check_approval(Character, threshold = "hookup") and len(get_visible_Characters(Player.location)) >= 1:'
#
#perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn
#
#echo -e "${BGreen}${fn} patched$NC"


#============= ./core/sex/request.py
# New public sex logic

#>>>>>>>allow request to go through
fn='./core/sex/request.py'
cp $fn $fn.orig

#patt='if Location not in store.GameState\.BEDROOMS and not Location\.check_trait\("shower"\)'
#repl='if not Character.check_trait("exhibitionist") and Location not in store.GameState.BEDROOMS and not Location.check_trait("shower")'

#    if not Group or Room is None or Room is store.Away or (Room is not store.Player.Room and all(Room is not C.Room for C in Group)):
patt='(?P<ws> +)Group = set\(as_Character_list\(Characters\)\)'
repl='$+{ws}Group = set\(as_Character_list\(Characters\)\)\n$+{ws}if len([c for c in Group if not c.check_trait("exhibitionist")]) <= 0:\n$+{ws}$+{ws}return True\n\n'
perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn



echo -e "${BGreen}${fn} patched$NC"


#>>>>>>>enable button to show up even in "bad" locations
#The below as unified and, somehow not, as of v0.9c stable. This was still the case during the v0.9c-beta
#fn='./interfaces/interactions.rpy'
#cp $fn $fn.orig
#
#patt='if check_approval\(Character, threshold = "hookup"\) and len\(Player\.Location\.Visible\) == 1 and Player\.Location in \{Character\.Room, Player\.Room\} and not Player\.Location\.Shower\.Visible:'
#repl='if check_approval(Character, threshold = "hookup") and (Character.check_trait("exhibitionist") or (len(Player.Location.Visible) == 1 and Player.Location in {Character.Room, Player.Room} and not Player.Location.Shower.Visible)):'
#perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn
#
#echo -e "${BGreen}${fn} patched$NC"

fn='./interfaces/interactions.rpy'
cp $fn $fn.orig

patt='if check_approval\(Character, threshold = "hookup"\) and len\(Player\.Location\.Visible\) == 1 and Player\.Location in \{Character\.Room, Player\.Room\} and not Player\.Location\.Shower\.Visible:'
repl='if check_approval(Character, threshold = "hookup") and (Character.check_trait("exhibitionist") or (len(Player.Location.Visible) == 1 and Player.Location in {Character.Room, Player.Room} and not Player.Location.Shower.Visible)):'
perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn

echo -e "${BGreen}${fn} patched$NC"



#>>>>>>>>giving another way (the other is via wearing cum 10 or more times) to add the trait exhibitionist
fn='./core/clothing/interfaces.py'
cp $fn $fn.orig

patt='(?P<tabs> +)if has_Outfit_changed\(Character\):'
repl='$+{tabs}if check_approval(Character, threshold = "exhibitionism"):\n$+{tabs}    Character.give_trait("exhibitionist")\n\n$+{tabs}if has_Outfit_changed(Character):'
perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn

echo -e "${BGreen}${fn} patched$NC"




#=========== ./scripts/mechanics/movement.rpy
# No longer needed as there's a game mechanic to allow the character to wear cum
#I was wrong about the above. They will wear cum, but when changing clothes or moving, they will clean it off. The code was also change to a different location
#fn='./scripts/mechanics/movement.rpy'
#cp $fn $fn.orig
#
##character won't wipe off cum when exiting bed room after wearing cum 10 times
#patt='                if temp_Characters\[0\]\.spunk\[location\]'
#repl='                if temp_Characters[0].History.check("wear_cum") < 10 and temp_Characters[0].spunk[location]'
#
#perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn
#
#echo -e "${BGreen}${fn} patched$NC"


#=========== ./core/mechanics/sex/utilities.rpy
#./core/mechanics/sex/utilities.rpy
#
#    python:
#        if (not ongoing_Event or has_Action_control) and not automatic:
#            for C in Present:
#                for location in list(C.spunk.keys()):
#                    if C.spunk[location]:
#                        if location != "mouth":
#                            clean_cum_mess(C)
#                        else:
#                            C.spunk[location] = 0 
#                            C.persistent_spunk[location] = 0
#
#    return



##=========== ./core/mechanics/clothing.rpy
##./core/mechanics/clothing.rpy
#fn='./core/mechanics/clothing.rpy'
#cp $fn $fn.orig
## will leave cum on if wore cum 10 or more times
#patt='if mess:'
#repl='if C.History.check("wear_cum") < 10 and mess:'
#
#perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn
#
#echo -e "${BGreen}${fn} patched$NC"
#
##                    elif C.destination in public_Locations and not C.check_trait("exhibitionist"):
## this is fixing a bug with the current code for walking around with cum. The clean_cum() function can crash because it's running an interaction when you're in an interaction
##=========== core/mechanics/behavior.rpy
#fn='./core/mechanics/behavior.rpy'
#cp $fn $fn.orig
## will leave cum on if wore cum 10 or more times
##/core/locations/wandering.py
##                    if not C.check_trait("wearing_cum") or (C.Destination in PUBLIC_LOCATIONS and not C.check_trait("exhibitionist")):
#
##./core/clothing/behavior.py
##        if C in ALL_COMPANIONS and any(C.spunk.values()):
##            if not C.check_trait("wearing_cum"):
##                clean = True
##            elif C.Destination in PUBLIC_LOCATIONS and not C.check_trait("exhibitionist"):
##                clean = True
##
##        if clean:
##            if renpy.showing(f"{C.tag}_sprite") and not instant and not store.black_screen[0]:
##                clean_cum(C)
##            else:
##                C.spunk.clear()
#
#
#patt='elif C\.destination in public_Locations and not C\.check_trait\("exhibitionist"\)'
#repl='elif C.destination in public_Locations and not C.check_trait("exhibitionist") and False'
#
#perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn
#
#echo -e "${BGreen}${fn} patched$NC"

#"./core/sex/mess.py"
#    if option == "wear_cum":
#        Character.give_trait("wearing_cum")

#============= ./core/sex/mess.py new (v0.9c) method of wearing cum
#if asked to wear cum 10 time or more, will add "exhibitionist trait, which will allow them to keep wearing cum.
fn='./core/sex/mess.py'
cp $fn $fn.orig
patt='Character\.give_trait\("wearing_cum"\)'
repl='Character.give_trait("wearing_cum")\n\n    if Character.History.check("wear_cum") >= 10:\n        Character.give_trait("exhibitionist")'

perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn

echo -e "${BGreen}${fn} patched$NC"


#thought they unified this finally. Guess not. Guess all that abstraction didn't even prevent copy/past coding
#skips the clean cum logic in changing clothes, while in a party, for moving to different locations
fn='./core/clothing/appropriateness.py'
cp $fn $fn.orig
patt='if mess:'
repl='if not C.check_trait("exhibitionist") and mess:'

perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn

echo -e "${BGreen}${fn} patched$NC"



#========== ./definitions/player.rpy
# Rolling in my own achievement points
fn='./definitions/player.rpy'
cp $fn $fn.orig
#            self.call_sign: str = self.name
# Adding achievePoints to achievement_points total
patt='(?P<tabs> +)self\.call_sign: str = self\.name'
repl='$+{tabs}self.call_sign: str = self.name\n$+{tabs}self.achievePoints = 0'

perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn


# Adding achievePoints to achievement_points total
patt='(?P<tabs> +)points = 0'
repl='$+{tabs}points = 0 + self.achievePoints'

perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn

echo -e "${BGreen}${fn} patched$NC"

#========== ./interfaces/phone.rpy
#./interfaces/phone/achievements.rpy
# Adding GUI for acheivement points 
fn='./interfaces/phone/achievements.rpy'
cp $fn $fn.orig

patt='(?P<t1> +)text "\[Player\.achievement_points\]"(?P<anchor> anchor \([0-9,. ]+\))(?P<pos> pos \([0-9,. ]+\)):[\n]+(?P<t2> +)size (?P<size>[0-9]+)[\n ]+color "(?P<color>#[0-9A-Fa-f]+)"'
repl='$+{t1}textbutton "{size=$+{size}}{color=$+{color}}" + "[Player.achievement_points]"$+{anchor}$+{pos}:\n$+{t2}action SetVariable("Player.achievePoints", int(Player.achievePoints) + int(500))'

perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn

echo -e "${BGreen}${fn} patched$NC"

#=========== ./interfaces/base.rpy 
#fn='./scripts/interfaces/base.rpy' 
fn='./interfaces/base.rpy'
cp $fn $fn.orig

#writes into main menu that cheat is on
#        textbutton _("Q.Load") action QuickLoad() text_size quick_text_size
#            textbutton _("Q.Load") action QuickLoad() text_size quick_size
patt='(?P<t1> +)textbutton _\("Q.Load"\) action QuickLoad\(\) text_size quick_size'
repl='$+{t1}textbutton _("Q.Load") action QuickLoad() text_size quick_size\n\n$+{t1}textbutton _("CheatV'$v'"):\n$+{t1}    action NullAction()'

perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn
echo -e "${BGreen}${fn} patched$NC"

#=========== ./interfaces/main_menu.rpy
#fn='./scripts/interfaces/main_menu.rpy'
#=========== ./interfaces/main.rpy
#fn='./scripts/interfaces/main.rpy'
fn='./interfaces/main.rpy'
cp $fn $fn.orig

#writes into main menu that cheat is on
patt='    text "\[config.version\]" anchor \(1.0, 0.5\) pos \(0.157, 0.96\):\n        size 25'
repl='    text "[config.version]" anchor (1.0, 0.5) pos (0.157, 0.96):\n        size 25\n    frame:\n        xalign .5\n        yalign 0\n        text("Cheats enabled!")'

perl -0777 -i -pe 's/'"$patt"'/'"$repl"'/mg' $fn
echo -e "${BGreen}${fn} patched$NC"

IFS=$bkupIFS

echo -e "${BGreen}DONE!$NC"
exit 0
