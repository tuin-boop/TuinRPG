// Original actor/weapon files are copied verbatim; this bridge controls only spawning.
class TuinCompanion : Actor
{
 static void Reconcile()
 {
  if(level.MapName=="TITLEMAP")return;
  let old=ThinkerIterator.Create('TuinCompanion');Actor legacy;
  while((legacy=Actor(old.Next())))legacy.Destroy();
  bool enabled=TuinRPGHandler.CVInt('tuin_companion',0) && !deathmatch;
  if(!enabled)
  {
   let it=ThinkerIterator.Create('NNR_JohnMarine');Actor buddy;
   while((buddy=Actor(it.Next())))buddy.Destroy();return;
  }
  for(int p=0;p<8;p++)if(playerInGame[p] && players[p].mo && players[p].mo.Health>0)
  {
   Actor owner=players[p].mo;TuinHeartCompanion kept;
   let it=ThinkerIterator.Create('NNR_JohnMarine');NNR_JohnMarine buddy;
   while((buddy=NNR_JohnMarine(it.Next())))
   {
    if(buddy.master==owner && buddy is 'TuinHeartCompanion' && !kept)kept=TuinHeartCompanion(buddy);
    else if(buddy.master==owner || !buddy.master || buddy.master.Health<=0)buddy.Destroy();
   }
   if(!kept)
   {kept=TuinHeartCompanion(Actor.Spawn('TuinHeartCompanion',owner.Pos,NO_REPLACE));
    if(kept){kept.master=owner;kept.Warp(owner,-64,-40,0,0,WARPF_STOP|WARPF_TOFLOOR);}}
   if(kept && !owner.FindInventory('TuinCompanionChatter'))owner.GiveInventoryType('TuinCompanionChatter');
  }
  for(int p=0;p<8;p++)if(playerInGame[p] && players[p].mo && !players[p].mo.FindInventory('FriendMarineProtection'))
   players[p].mo.GiveInventoryType('FriendMarineProtection');
 }
 States { Spawn: PLAY A -1; Stop; }
}
// Original follow/combat movement and recovery remain inherited. Only the
// appearance and attack entry points change for the supplied character.
class TuinHeartCompanion : NNR_JohnMarine
{
 bool HeartResting;
 int RestUntil,LastReviveAt;
 TuinHeartRestMarker RestHeart;
 void HeartReformEffect(bool revival)
 {
  Vector3 center=Pos+(0,0,30);
  Actor.Spawn('TuinHeartHalo',center,NO_REPLACE);
  for(int i=0;i<24;i++)
  {
   double heading=i*15;double ring=revival?24:0;
   let spark=Actor.Spawn('TuinHeartSpark',center+(cos(heading)*ring,sin(heading)*ring,(i%3)*3),NO_REPLACE);
   if(!spark)continue;
   double speed=revival?-1.8:FRandom(1.2,2.7);
   spark.Scale=(.22+(i%3)*.06,.22+(i%3)*.06);
   spark.Vel=(cos(heading)*speed,sin(heading)*speed,FRandom(.1,1.));
  }
 }
 void BeginHeartRest()
 {
  if(HeartResting)return;
  HeartResting=true;RestUntil=level.time+350;target=null;Vel=(0,0,0);
  bSHOOTABLE=false;bSOLID=false;bINVISIBLE=true;A_SetHealth(default.Health);
  HeartReformEffect(false);
  if(RestHeart)RestHeart.Destroy();
  RestHeart=TuinHeartRestMarker(Actor.Spawn('TuinHeartRestMarker',Pos+(0,0,30),NO_REPLACE));
  if(RestHeart)RestHeart.master=self;
  let chat=master?TuinCompanionChatter(master.FindInventory('TuinCompanionChatter')):null;
  if(chat){chat.MessageTicks=chat.GapTicks=0;chat.StopVoice();}
 }
 void FinishHeartRest()
 {
  if(RestHeart){RestHeart.Destroy();RestHeart=null;}
  bSOLID=true;
  if(master && master.Health>0)
  {
   for(int i=0;i<16;i++)
   {
    double heading=master.Angle+180+i*22.5;
    Vector3 point=master.Pos+(cos(heading)*112,sin(heading)*112,0);
    if(Warp(master,point.X,point.Y,point.Z,0,WARPF_STOP|WARPF_ABSOLUTEPOSITION|WARPF_TOFLOOR))break;
   }
  }
  // If a crowded room has no free space, remain nonblocking until clear.
  if(!TestMobjLocation())bSOLID=false;
  HeartResting=false;RestUntil=0;bINVISIBLE=false;bSHOOTABLE=true;
  A_SetHealth(default.Health);A_SetRenderStyle(.25,STYLE_Translucent);LastReviveAt=level.time;
  NextTargetScan=level.time+18;HeartReformEffect(true);
 }
 override bool IsJay(){return true;} // Suppress Romero/Carmack voice lines.
 override int Member(){return 1;}
 void FireHeart()
 {
  if(HeartResting || !bSHOOTABLE || !CombatTarget(target) || !CheckSight(target))return;
  A_FaceTarget();LastShotTime=level.time;IdleTic=0;
  A_SpawnProjectile('TuinCompanionHeart');A_AlertMonsters(0,AMF_TARGETEMITTER);
 }
 override void Tick()
 {
  Super.Tick();
  // Upgrade a save made during the original addon's older downed animation.
  if(!HeartResting && !bSHOOTABLE){SetStateLabel('FakeDeath');return;}
  if(HeartResting){Vel=(0,0,0);return;}
  sprite=GetSpriteIndex('THCG');frame=0;
  if(Alpha<1.){double fade=min(1.,Alpha+.08);A_SetRenderStyle(fade,fade>=1.?STYLE_Normal:STYLE_Translucent);}
  if(!bSOLID){bSOLID=true;if(!TestMobjLocation())bSOLID=false;}
 }
 Default { Tag "Companion"; Species "TuinHeartCompanion"; Scale .48; PainSound ""; }
 States
 {
 FakeDeath:
  TNT1 A 0 {BeginHeartRest();}
  TNT1 A 350;
  TNT1 A 0 {FinishHeartRest();}
  Goto See;
 Spawn:
  THCG A 1 A_Look;
  TNT1 A 0 A_CheckSight("TeleTic");
  Loop;
 Melee:
 Missile:
  THCG A 4 A_FaceTarget;
  THCG A 6 {FireHeart();}
  THCG A 6 {FireHeart();}
  THCG A 6 {FireHeart();}
  THCG A 6 {FireHeart();}
  THCG A 24;
  Goto See;
 }
}
class TuinHeartRestMarker : Actor
{
 int Age;
 override void Tick()
 {
  Super.Tick();let girl=TuinHeartCompanion(master);
  if(!girl || !girl.HeartResting){Destroy();return;}
  Age++;
  double pulse=.75+sin(Age*8)*.10;Scale=(pulse,pulse);
  SetOrigin(girl.Pos+(0,0,30+sin(Age*4)*3),false);
  if(Age%5==0)
  {
   double heading=Age*11;
   let spark=Actor.Spawn('TuinHeartSpark',Pos+(cos(heading)*20,sin(heading)*20,sin(heading)*4),NO_REPLACE);
   if(spark)spark.Vel=(0,0,.2);
  }
 }
 Default {Radius 1;Height 1;Scale .75;Alpha .85;RenderStyle "Add";+NOBLOCKMAP +NOGRAVITY +NOINTERACTION}
 States {Spawn: THRT A 1 Bright;Loop;}
}
class TuinHeartHalo : Actor
{
 override void Tick(){Super.Tick();Scale=(Scale.X+.035,Scale.Y+.035);}
 Default {Radius 1;Height 1;Scale .6;Alpha .9;RenderStyle "Add";+NOBLOCKMAP +NOGRAVITY +NOINTERACTION}
 States {Spawn: THRT B 1 Bright A_FadeOut(.04);Loop;}
}
class TuinCompanionHeart : Actor
{
 int TrailClock;
 override void Tick()
 {
  Super.Tick();
  if(bMISSILE && ++TrailClock%3==0)
  {
   let spark=Actor.Spawn('TuinHeartSpark',Pos,NO_REPLACE);
   if(spark)spark.Vel=(FRandom(-.15,.15),FRandom(-.15,.15),.25);
  }
 }
 void HeartBurst()
 {
  for(int i=0;i<6;i++)
  {
   let spark=Actor.Spawn('TuinHeartSpark',Pos,NO_REPLACE);
   if(!spark)continue;double heading=i*60;
   spark.Scale=(.24,.24);spark.Vel=(cos(heading)*1.5,sin(heading)*1.5,FRandom(.25,1.));
  }
 }
 Default
 {
  Projectile;Radius 6;Height 8;Speed 22;DamageFunction (random[TuinHeartDamage](20,40));
  DamageType "FriendMarineDamage";Species "TuinHeartCompanion";
  +NOGRAVITY +MTHRUSPECIES
  Scale .48;RenderStyle "Add";Alpha 1;
 }
 States
 {
 Spawn: THRT A 2 Bright; Loop;
 Death: THRT B 4 Bright {HeartBurst();} THRT B 4 Bright A_FadeOut(.5); Stop;
 }
}
class TuinHeartSpark : Actor
{
 Default
 {Radius 1;Height 1;Scale .14;Alpha .65;RenderStyle "Add";+NOBLOCKMAP +NOGRAVITY +NOINTERACTION}
 States { Spawn: THRT A 2 Bright A_FadeOut(.12); Loop; }
}
class TuinCompanionPuff : BulletPuff { Default { DamageType "TuinCompanion"; } }
class TuinCompanionProtection : Inventory
{
 Default { Inventory.MaxAmount 1; +INVENTORY.UNDROPPABLE +INVENTORY.UNCLEARABLE }
}
