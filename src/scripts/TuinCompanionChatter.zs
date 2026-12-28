// Original fictional dialogue. Timing/bag are inventory state, preserved in saves.
class TuinCompanionChatter : Inventory
{
 int Remaining,MessageTicks,LineIndex,LastLine;
 bool Started;
 Array<int> Bag;
 Array<int> Events;
 String EventMap;
 int EventMask,EventKind,EventVariant,GapTicks,SeenSecrets;
 bool EventMessage;
 int TypedTicks,VoiceWait,LastVoice,VoiceSerial;
 bool VoiceOwned;
 clearscope String MessageText(){return EventMessage?Reaction(EventKind,EventVariant):Line(LineIndex);}
 clearscope int VisibleChars(double frac=0)
 {return clamp(int(max(0.,TypedTicks+frac-7)*.85),0,MessageText().Length());}
 void StopVoice()
 {
  if(Owner && VoiceOwned && Owner.PlayerNumber()==consoleplayer)Owner.A_StopSound(CHAN_7);
  VoiceOwned=false;VoiceWait=0;
 }
 void BeginSpeech(){StopVoice();TypedTicks=0;}
 void UpdateSpeech()
 {
  TypedTicks++;
  if(VoiceWait>0)VoiceWait--;
  if(TypedTicks<7 || VisibleChars()>=MessageText().Length() || VoiceWait>0)return;
  int pick=Random[TuinCuteVoice](0,5);
  if(VoiceSerial>0 && pick==LastVoice)pick=(pick+1)%6;
  int durations[6]={39,39,42,42,46,60};
  LastVoice=pick;VoiceSerial++;VoiceWait=durations[pick]+2;VoiceOwned=true;
  if(Owner && Owner.PlayerNumber()==consoleplayer)
   Owner.A_StartSound(Sound(String.Format("tuin/companion/babble%d",pick+1)),CHAN_7,CHANF_DEFAULT,.85,ATTN_NONE);
 }
 clearscope static String Reaction(int kind,int variant)
 {
  String lines[24]={
   "Every demon down! You were amazing!",
   "All clear! I knew we made a perfect team.",
   "No monsters left. Victory hearts for you!",
   "Every item collected! Not a single treasure left behind.",
   "We got all the goodies! Your pockets must be so happy.",
   "All items found! That's some very cute scavenging.",
   "Every secret found! You clever little treasure hunter!",
   "No secrets left! Even the walls couldn't hide from us.",
   "All secrets uncovered! I vote for a victory dance.",
   "Boss down! That's what happens when you mess with our team!",
   "We did it! Big scary boss, meet tiny adorable hearts.",
   "That boss needed a little less attitude and a lot more heart.",
   "Something big just arrived. Stay close; we've got this!",
   "Boss time! I'll bring the hearts. You bring the courage.",
   "Big horns, tiny manners. Let's teach that boss some kindness!",
   "Half the demons down! You're doing wonderfully.",
   "Halfway through the monsters! Keep that brave little heart going.",
   "That's half the bad guys gone. Our team is on a roll!",
   "A level up! Look at you getting even more amazing.",
   "Stronger already? I'm cheering for you!",
   "Level up! That's my favorite kind of glow-up.",
   "Our first secret! I knew your curious side would pay off.",
   "A hidden room! This adventure just got even cuter.",
   "Secret found! Let's see what the sneaky walls were keeping."
  };
  return lines[clamp(kind,0,7)*3+clamp(variant,0,2)];
 }
 void SyncMap()
 {
  if(EventMap==level.MapName)return;
  EventMap=level.MapName;EventMask=0;Events.Clear();MessageTicks=GapTicks=0;EventMessage=false;
  StopVoice();TypedTicks=0;
  SeenSecrets=level.found_secrets;
  // Enabling in an existing save does not replay old halfway/secret discoveries.
  if(level.total_monsters>0 && level.killed_monsters*2>=level.total_monsters)EventMask|=1<<5;
 }
 void QueueEvent(int kind)
 {
  if(kind<0 || kind>7 || !TuinRPGHandler.CVInt('tuin_companion',0))return;
  SyncMap();
  if(kind!=3 && (EventMask&(1<<kind)))return;
  EventMask|=1<<kind;
  if(EventMessage && MessageTicks>0 && EventKind==kind)return;
  for(int i=0;i<int(Events.Size());i++)if(Events[i]==kind)return;
  if(kind==3)for(int i=int(Events.Size())-1;i>=0;i--)if(Events[i]==4)Events.Delete(i);
  if(Events.Size()<8)Events.Push(kind);
  // Important events gracefully fade an idle quip, rather than talking over it.
  if(!EventMessage && MessageTicks>24)MessageTicks=24;
 }
 static void Notify(int kind)
 {
  for(int p=0;p<8;p++)if(playerInGame[p] && players[p].mo)
  {let chat=TuinCompanionChatter(players[p].mo.FindInventory('TuinCompanionChatter'));if(chat)chat.QueueEvent(kind);}
 }
 void SayEvent(int kind)
 {
  EventMessage=true;EventKind=kind;EventVariant=Random[TuinCuteChat](0,2);
  BeginSpeech();
  MessageTicks=280;Remaining=Delay();
 }
 clearscope static String Line(int index)
 {
  String lines[30]={
   "A little courage, a little chaos, and a lot of hearts!",
   "Stay close! Hell is less scary with you here.",
   "That Cacodemon looks like a very grumpy balloon.",
   "I brought hearts. You brought the boom. Perfect team!",
   "Pink is absolutely a tactical color.",
   "No demon is ruining our little adventure today!",
   "Can the next secret room have snacks? Please?",
   "You find the keycards. I'll handle the heart delivery.",
   "Red, blue, yellow... why is there no pink key?",
   "That Imp needs a hug. A projectile-shaped hug.",
   "Careful with the green goo! Those boots are too cute.",
   "I believe in you. And in your extremely loud shotgun.",
   "One heart for you, six for the demons. Fair is fair!",
   "Being adorable is hard work. So is saving the world.",
   "If we get lost, let's call it the scenic route.",
   "Your armor could use a tiny heart sticker.",
   "I'll watch your back. You keep being brave.",
   "Pinky is a cute name for such terrible manners.",
   "Is that a secret wall, or am I just being hopeful?",
   "Hell's decorating needs work. More pink, fewer skulls.",
   "I don't need a BFG. I've got a very big heart!",
   "That Revenant is all bones and bad attitude.",
   "We make a pretty good little demon-cleanup crew.",
   "Don't forget to breathe between all the kabooms.",
   "My horns are cute. Their horns are a design problem.",
   "Every scary hallway is easier when we go together.",
   "Teleporters make my hair all fluffy!",
   "Treasure first, victory dance second. Deal?",
   "Even Hell can't stop a little kindness. Or a lot of hearts.",
   "When this is over, we're taking a very cozy break."
  };
  return lines[clamp(index,0,29)];
 }
 static int Delay(){return Random[TuinCuteChat](180,300)*35;}
 void Say()
 {
  EventMessage=false;
  if(Bag.Size()==0)for(int i=0;i<30;i++)Bag.Push(i);
  int pick=Random[TuinCuteChat](0,Bag.Size()-1);
  if(Bag.Size()==30 && Started && Bag[pick]==LastLine)pick=(pick+1)%30;
  LineIndex=Bag[pick];Bag.Delete(pick);LastLine=LineIndex;Started=true;
  BeginSpeech();
  MessageTicks=280;Remaining=Delay();
 }
 override void Tick()
 {
  Super.Tick();
  if(!Owner || !Owner.player || Owner.Health<=0 || !TuinRPGHandler.CVInt('tuin_companion',0))
  {MessageTicks=0;StopVoice();return;}
  TuinHeartCompanion girl;let it=ThinkerIterator.Create('TuinHeartCompanion');TuinHeartCompanion candidate;
  while((candidate=TuinHeartCompanion(it.Next())))if(candidate.master==Owner){girl=candidate;break;}
  if(!girl || !girl.bSHOOTABLE || girl.Health<=5){MessageTicks=GapTicks=0;StopVoice();return;}
  SyncMap();
  if(level.total_monsters>0 && level.killed_monsters*2>=level.total_monsters && level.killed_monsters<level.total_monsters)QueueEvent(5);
  if(SeenSecrets==0 && level.found_secrets>0 && level.found_secrets<level.total_secrets)QueueEvent(7);
  SeenSecrets=level.found_secrets;
  if(MessageTicks>0)
  {UpdateSpeech();if(--MessageTicks==0){GapTicks=70;StopVoice();}return;}
  if(GapTicks>0){GapTicks--;return;}
  let handler=TuinRPGHandler(EventHandler.Find('TuinRPGHandler'));
  int playerNumber=Owner.PlayerNumber();
  if(handler && (handler.JohnCommentTics[playerNumber]>0 || handler.JohnDialogueGap[playerNumber]>0 || handler.HasPendingJohn(playerNumber)))return;
  if(Events.Size()>0){int kind=Events[0];Events.Delete(0);SayEvent(kind);return;}
  if(Remaining<=0){Remaining=Delay();return;}
  if(--Remaining==0)Say();
 }
 ui static void Draw(Actor pawn,double frac)
 {
  let chat=pawn?TuinCompanionChatter(pawn.FindInventory('TuinCompanionChatter')):null;
  if(!chat || chat.MessageTicks<=0 || pawn.Health<=0 || !TuinRPGHandler.CVInt('tuin_companion',0))return;
  double w=Screen.GetWidth(),h=Screen.GetHeight(),s=min(w/1280.,h/900.);
  double width=350*s,height=108*s,x=w-width-16*s,y=24*s;
  if(TuinRPGHandler.CVInt('tuin_minimap_enabled',1))
  {
   int size=clamp(TuinRPGHandler.CVInt('tuin_minimap_size',320),140,min(520,int(h)-32));
   double left=8+(w-size-16)*clamp(TuinRPGHandler.CVFloat('tuin_minimap_horizontal',.98),0.,1.);
   double top=8+(h-size-16)*clamp(TuinRPGHandler.CVFloat('tuin_minimap_vertical',.02),0.,1.);
   if(x+width>left && x<left+size && y+height>top && y<top+size)
   {x=max(10*s,left-width-14*s);y=max(12*s,top);}
  }
  double elapsed=(280-chat.MessageTicks+frac)/35.;
  double enter=clamp(elapsed/.4,0.,1.);enter=1-(1-enter)*(1-enter)*(1-enter);
  double fade=clamp((chat.MessageTicks-frac)/24.,0.,1.);double alpha=enter*fade;
  x+=(1-enter)*24*s+(1-fade)*18*s;
  Screen.Dim(Color(3,12,24),.94*alpha,int(x),int(y),int(width),int(height));
  Screen.Dim(Color(255,85,175),alpha,int(x),int(y),int(3*s),int(height));
  TextureID portrait=TexMan.CheckForTexture("graphics/HeartCompanion/Portrait.png",TexMan.Type_Any);
  Screen.DrawTexture(portrait,false,x+6*s,y+7*s,DTA_DestWidthF,94*s,DTA_DestHeightF,94*s,DTA_Alpha,alpha);
  Font font=Font.GetFont('TinyBaby');double scale=1.15*s;
  Screen.DrawText(font,Font.CR_PURPLE,x+106*s,y+13*s,"COMPANION",DTA_ScaleX,1.3*s,DTA_ScaleY,1.3*s,DTA_Alpha,alpha);
  // Wrap the complete sentence first so words never jump lines while typing.
  let text=font.BreakLines(chat.MessageText(),int((width-118*s)/scale));
  int characters=chat.VisibleChars(frac);
  for(int i=0;i<text.Count();i++)
  {
   String row=text.StringAt(i);int count=clamp(characters,0,row.Length());
   if(count>0)Screen.DrawText(font,Font.CR_WHITE,x+106*s,y+(35+i*14)*s,row.Left(count),DTA_ScaleX,scale,DTA_ScaleY,scale,DTA_Alpha,alpha);
   characters-=row.Length()+1;
  }
 }
 Default {Inventory.MaxAmount 1;+INVENTORY.UNDROPPABLE +INVENTORY.UNCLEARABLE +INVENTORY.KEEPDEPLETED}
}
