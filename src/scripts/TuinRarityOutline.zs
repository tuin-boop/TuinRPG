// Camera-relative four-pass stencil silhouettes adapted from the user-supplied
// Doom Fighters Enhanced/source/elite.zs (DFEliteEdge). No combat copies are made.
class TuinRarityEdge : Actor
{
 int Corner;
 bool Placed,Counted;
 TuinRPGHandler BudgetOwner;
 clearscope static Actor Eye()
 {
  if(consoleplayer<0 || consoleplayer>=8 || !playerInGame[consoleplayer])return null;
  Actor eye=players[consoleplayer].camera;if(!eye)eye=players[consoleplayer].mo;return eye;
 }
 static bool Eligible(Actor body,TuinMonsterData data)
 {
  Actor eye=Eye();
  return TuinRPGHandler.CVInt('tuin_rarity_outline_enabled',1) && eye && body && data &&
   data.MonsterRarity>=2 && body.Health>0 && !body.bFRIENDLY && !body.bDORMANT && !body.bINVISIBLE &&
   body.Alpha>0 && body.Distance3D(eye)<1000 && abs(Actor.deltaangle(eye.Angle,eye.AngleTo(body,true)))<105 && eye.CheckSight(body);
 }
 override void PostBeginPlay()
 {
  Super.PostBeginPlay();BudgetOwner=TuinRPGHandler(EventHandler.Find('TuinRPGHandler'));
  if(BudgetOwner){BudgetOwner.OutlinePassCount++;Counted=true;}
 }
 override void OnDestroy()
 {
  if(Counted && BudgetOwner)BudgetOwner.OutlinePassCount=max(0,BudgetOwner.OutlinePassCount-1);
  Counted=false;Super.OnDestroy();
 }
 Default
 {
  +NOINTERACTION +NOBLOCKMAP +NOGRAVITY +NOCLIP +NOTIMEFREEZE
  RenderStyle "Stencil";StencilColor "28b4ff";
 }
 States {Spawn:TNT1 A -1 Bright;Stop;}
 override void Tick()
 {
  Super.Tick();Actor body=target;Actor eye=Eye();
  // The owner checks sight and rarity once for all four passes.
  if(!body || !eye || body.Health<=0 || body.bINVISIBLE || body.Alpha<=0){Destroy();return;}
  Vector3 origin=eye.Pos;
  if(eye.player)origin.Z=eye.player.ViewZ;
  Vector3 delta=body.Pos-origin;double distance=delta.Length();
  if(distance<24){sprite=GetSpriteIndex('TNT1');Placed=false;return;}
  // Matching sprite/frame/angle also selects the matching engine voxel frame.
  sprite=body.sprite;frame=body.frame;Angle=body.Angle;Roll=body.Roll;
  double depth=1.+7./distance;
  double width=clamp(distance*.0045,.77,2.4);
  double heading=45.+90.*Corner;
  Vector2 side=AngleToVector(eye.Angle-90,width*cos(heading));
  SetOrigin(origin+delta*depth+(side,sin(heading)*width),Placed);
  Scale=body.Scale*depth;Placed=true;
 }
}
class TuinRareEdge : TuinRarityEdge {Default {StencilColor "28b4ff";}}
class TuinEliteEdge : TuinRarityEdge {Default {StencilColor "ff6818";}}
class TuinLegendaryEdge : TuinRarityEdge {Default {StencilColor "ffaa20";}}
class TuinMythicEdge : TuinRarityEdge {Default {StencilColor "be28ff";}}
class TuinBossEdge : TuinRarityEdge {Default {StencilColor "ff1840";}}
