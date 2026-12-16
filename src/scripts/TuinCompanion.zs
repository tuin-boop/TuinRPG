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
 override bool IsJay(){return true;} // Suppress Romero/Carmack voice lines.
 override int Member(){return 1;}
 void FireHeart()
 {
  if(!CombatTarget(target) || !CheckSight(target))return;
  A_FaceTarget();LastShotTime=level.time;IdleTic=0;
  A_SpawnProjectile('TuinCompanionHeart');A_AlertMonsters(0,AMF_TARGETEMITTER);
 }
 override void Tick()
 {
  Super.Tick();sprite=GetSpriteIndex('THCG');frame=0;
 }
 Default { Tag "Companion"; Species "TuinHeartCompanion"; Scale .48; PainSound ""; }
 States
 {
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
