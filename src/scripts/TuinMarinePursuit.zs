// A map-local route graph learned from real player movement and interactions.
class TuinMarineNode : Object play
{
    Vector3 Pos;
    int SectorIndex;
    Array<int> Links;
    void Link(int index)
    {
        for(int i=0;i<int(Links.Size());i++)if(Links[i]==index)return;
        if(Links.Size()<16)Links.Push(index);
    }
}
class TuinMarineUse : Object play
{
    int LineIndex,Side,Activation,Replays;
    Vector3 Pos;
}
class TuinMarineTeleport : Object play
{
    int LineIndex,Side,Activation,Special,FromNode,ToNode,At,Replays;
    int Args[5];
    Vector3 Entry,Exit;
}
class TuinMarinePursuit : Object play
{
    static int HealthForLevel(int playerLevel){return 200+100*max(0,playerLevel-1);}
    Array<TuinMarineNode> Nodes;
    Array<TuinMarineUse> Uses;
    Array<TuinMarineTeleport> Teleports;
    TuinMarineTeleport PendingTeleport[8];
    Array<class<Inventory> > LearnedKeys;
    int LastNode[8],LastSample[8]; // node index + 1; zero means no history.
    int Baseline,Pending,Spawned,Attempts,SpawnAt;
    bool Initialized,Checked,ManualTest;
    static int LivingMarines()
    {
        int count=0;let it=ThinkerIterator.Create('TuinEvilMarine');Actor marine;
        while((marine=Actor(it.Next())))if(marine.Health>0)count++;
        return count;
    }
    bool QueueAmbush(TuinRPGHandler h,int count,bool manual=false)
    {
        Pending=min(clamp(count,1,3),max(0,3-LivingMarines()));
        if(Pending<=0)return false;
        ManualTest=manual;Attempts=Spawned=0;
        h.MarineBannerStart=h.NextBannerSlot();h.MarineBannerDetail=String.Format("%d ROGUE MARINES / THEY KNOW YOUR ROUTE",Pending);
        SpawnAt=max(level.time+70,h.MarineBannerStart+70);return true;
    }
    static bool Reached(int killed,int total){return total>0 && killed*100>=total*85;}
    static bool WinsRoll(int roll){return roll>=0 && roll<50;}
    bool Decide(int killed,int roll,int squadSize)
    {
        if(Checked || !Reached(killed,Baseline))return false;
        Checked=true;
        if(!WinsRoll(roll))return false;
        Pending=clamp(squadSize,1,3);return true;
    }
    static int SideOf(Line line,Vector3 pos)
    {return (pos.X-line.v1.p.X)*line.delta.Y-(pos.Y-line.v1.p.Y)*line.delta.X<0?1:0;}
    static bool TeleportSpecial(int special)
    {return special==Teleport || special==Teleport_NoFog || special==Teleport_Line;}
    void BeforeTeleport(Actor pawn,Line line,int activation)
    {
        if(!pawn || !pawn.player || !line || !TeleportSpecial(line.special))return;
        int p=pawn.PlayerNumber();if(p<0 || p>=8)return;
        let link=new('TuinMarineTeleport');int previous=LastNode[p]-1;
        link.Side=previous>=0?SideOf(line,Nodes[previous].Pos):0;
        link.FromNode=Record(pawn,true);link.Entry=pawn.Pos;link.LineIndex=line.Index();
        link.Special=line.special;link.Activation=activation;link.At=level.time;
        for(int i=0;i<5;i++)link.Args[i]=line.args[i];
        PendingTeleport[p]=link;
    }
    void AfterTeleport(Actor pawn,Line line)
    {
        if(!pawn || !pawn.player || !line)return;
        int p=pawn.PlayerNumber();if(p<0 || p>=8)return;
        let link=PendingTeleport[p];
        if(!link || link.LineIndex!=line.Index() || link.At!=level.time)return;
        PendingTeleport[p]=null;
        if(link.FromNode<0 || (pawn.Pos-link.Entry).Length()<8 || Teleports.Size()>=256)return;
        // A teleporter is a directed connection, not a walkable corridor or a reverse route.
        LastNode[p]=0;link.ToNode=Record(pawn,true);link.Exit=pawn.Pos;
        if(link.ToNode<0 || link.ToNode==link.FromNode)return;
        Nodes[link.FromNode].Link(link.ToNode);
        for(int i=0;i<int(Teleports.Size());i++)
            if(Teleports[i].LineIndex==link.LineIndex && Teleports[i].FromNode==link.FromNode && Teleports[i].ToNode==link.ToNode)return;
        Teleports.Push(link);
    }
    bool HasTeleportEdge(int from,int to)
    {
        for(int i=0;i<int(Teleports.Size());i++)if(Teleports[i].FromNode==from && Teleports[i].ToNode==to)return true;
        return false;
    }
    bool FollowTeleport(TuinEvilMarine hunter,int from,int to)
    {
        for(int i=0;i<int(Teleports.Size());i++)
        {
            let link=Teleports[i];
            if(link.FromNode!=from || link.ToNode!=to || (hunter.Pos-link.Entry).Length()>72 ||
                link.LineIndex<0 || link.LineIndex>=int(level.Lines.Size()))continue;
            bool occupied=false;
            for(int p=0;p<8;p++)if(playerInGame[p] && players[p].mo && (players[p].mo.Pos-link.Exit).Length()<96)occupied=true;
            if(occupied)return false;
            Line line=level.Lines[link.LineIndex];
            double lengthSquared=line.delta.X*line.delta.X+line.delta.Y*line.delta.Y;
            Vector2 rel=hunter.Pos.XY-line.v1.p;
            double fraction=lengthSquared>0?clamp((rel.X*line.delta.X+rel.Y*line.delta.Y)/lengthSquared,0.,1.):0.;
            if((line.v1.p+line.delta*fraction-hunter.Pos.XY).Length()>32)continue;
            int special=line.special,oldArgs[5];uint flags=line.flags,activation=line.activation;
            for(int a=0;a<5;a++){oldArgs[a]=line.args[a];line.args[a]=link.Args[a];}
            // Replay the demonstrated teleporter even if a one-use trigger was consumed.
            // Restore its exact map state so this never rearms it for players.
            line.special=link.Special;line.flags|=Line.ML_MONSTERSCANACTIVATE;line.activation|=link.Activation;
            Vector3 old=hunter.Pos;
            bool activated=line.Activate(hunter,link.Side,link.Activation);
            line.special=special;line.flags=flags;line.activation=activation;
            for(int a=0;a<5;a++)line.args[a]=oldArgs[a];
            if(activated && (hunter.Pos-old).Length()>8)
            {link.Replays++;hunter.Path.Clear();hunter.PathAt=0;hunter.Repath=0;hunter.StuckTicks=0;return true;}
        }
        return false;
    }
    static bool NavigationSpecial(int special)
    {
        return special==Door_Open || special==Door_Raise || special==Door_LockedRaise || special==Generic_Door ||
            special==Plat_DownWaitUpStay || special==Plat_DownWaitUpStayLip || special==Generic_Lift ||
            special==Floor_LowerToLowest || special==Floor_RaiseToNearest || special==Floor_RaiseByValue ||
            special==Floor_LowerByValue || special==Generic_Floor || special==Stairs_BuildUp || special==Generic_Stairs;
    }
    static bool ReusableControl(int special)
    {
        // Permanent floor/stair changes are learned as terrain, not pressed again.
        return special==Door_Open || special==Door_Raise || special==Door_LockedRaise || special==Generic_Door ||
            special==Plat_DownWaitUpStay || special==Plat_DownWaitUpStayLip || special==Generic_Lift;
    }
    int Record(Actor pawn,bool force=false)
    {
        if(!pawn || !pawn.player || pawn.Health<=0)return -1;
        int p=pawn.PlayerNumber();if(p<0 || p>=8)return -1;
        int previous=LastNode[p]-1;
        if(!force && previous>=0 && (pawn.Pos-Nodes[previous].Pos).Length()<48)
        {LastSample[p]=level.time;return previous;}
        int node=-1,sector=pawn.CurSector.Index();
        for(int i=int(Nodes.Size())-1;i>=0;i--)
            if(Nodes[i].SectorIndex==sector && abs(Nodes[i].Pos.Z-pawn.Pos.Z)<12 && (Nodes[i].Pos-pawn.Pos).Length()<24)
            {node=i;break;}
        if(node<0)
        {
            if(Nodes.Size()>=4096)return previous;
            let point=new('TuinMarineNode');point.Pos=pawn.Pos;point.SectorIndex=sector;
            node=Nodes.Size();Nodes.Push(point);
        }
        if(previous>=0 && previous!=node && level.time-LastSample[p]<=35 && (Nodes[previous].Pos-pawn.Pos).Length()<192)
        {
            Nodes[previous].Link(node);
            // Reverse small steps and lift journeys; do not teach impossible jumps up large drops.
            bool lift=Nodes[previous].SectorIndex==sector && (Nodes[previous].Pos.XY-pawn.Pos.XY).Length()<48;
            if(Nodes[previous].Pos.Z-pawn.Pos.Z<=40 || lift)Nodes[node].Link(previous);
        }
        LastNode[p]=node+1;LastSample[p]=level.time;return node;
    }
    void RecordUse(Actor pawn,Line line,int activation)
    {
        if(!pawn || !pawn.player || !line || !NavigationSpecial(line.special))return;
        for(Inventory item=pawn.Inv;item;item=item.Inv)if(item is 'Key')
        {
            class<Inventory> key=(class<Inventory>)(item.GetClass());bool found=false;
            for(int i=0;i<int(LearnedKeys.Size());i++)if(LearnedKeys[i]==key)found=true;
            if(!found)LearnedKeys.Push(key);
        }
        Record(pawn,true);
        for(int i=0;i<int(Uses.Size());i++)if(Uses[i].LineIndex==line.Index())return;
        if(Uses.Size()>=1024)return;
        let use=new('TuinMarineUse');use.LineIndex=line.Index();use.Pos=pawn.Pos;
        use.Side=SideOf(line,pawn.Pos);use.Activation=activation;Uses.Push(use);
    }
    static bool ClearSegment(Actor actor,Vector3 position)
    {
        Vector3 delta=position-actor.Pos;double length=delta.Length();if(length<1)return true;
        FLineTraceData trace;
        bool hit=actor.LineTrace(VectorAngle(delta.X,delta.Y),length,-atan2(delta.Z,max(.01,delta.XY.Length())),TRF_THRUACTORS,0,0,0,trace);
        return !hit || trace.Distance>=length-4;
    }
    int Nearest(Actor actor)
    {
        int best=-1;double distance=1e30;
        for(int i=0;i<int(Nodes.Size());i++)
        {
            double d=(Nodes[i].Pos-actor.Pos).Length();
            if(d>=distance || d>256 || !ClearSegment(actor,Nodes[i].Pos))continue;
            distance=d;best=i;
        }
        return best;
    }
    bool Plan(Actor hunter,Actor pawn,out Array<int> path)
    {
        path.Clear();int start=Nearest(hunter),goal=Nearest(pawn);
        if(start<0 || goal<0)return false;
        Array<int> previous,queue;previous.Resize(Nodes.Size());
        for(int i=0;i<int(previous.Size());i++)previous[i]=-1;
        previous[start]=start;queue.Push(start);
        for(int head=0;head<int(queue.Size()) && previous[goal]<0;head++)
        {
            int current=queue[head];
            for(int i=0;i<int(Nodes[current].Links.Size());i++)
            {
                int next=Nodes[current].Links[i];if(next<0 || next>=int(Nodes.Size()) || previous[next]>=0)continue;
                previous[next]=current;queue.Push(next);
            }
        }
        if(previous[goal]<0)return false;
        Array<int> reverse;int at=goal;
        while(at!=start && reverse.Size()<Nodes.Size()){reverse.Push(at);at=previous[at];}
        reverse.Push(start);for(int i=int(reverse.Size())-1;i>=0;i--)path.Push(reverse[i]);
        return true;
    }
    bool UseNearby(TuinEvilMarine hunter)
    {
        for(int i=0;i<int(Uses.Size());i++)
        {
            let use=Uses[i];if((use.Pos-hunter.Pos).Length()>80 || use.LineIndex<0 || use.LineIndex>=int(level.Lines.Size()))continue;
            Line line=level.Lines[use.LineIndex];if(!ReusableControl(line.special))continue;
            double lengthSquared=line.delta.X*line.delta.X+line.delta.Y*line.delta.Y;
            Vector2 rel=hunter.Pos.XY-line.v1.p;
            double fraction=lengthSquared>0?clamp((rel.X*line.delta.X+rel.Y*line.delta.Y)/lengthSquared,0.,1.):0.;
            if((line.v1.p+line.delta*fraction-hunter.Pos.XY).Length()>72)continue;
            for(int key=0;key<int(LearnedKeys.Size());key++)
                if(!hunter.FindInventory(LearnedKeys[key]))hunter.GiveInventory(LearnedKeys[key],1);
            // Only replay a movement control actually demonstrated by a player.
            // Preserve the line's permissions; never replay exits, crushers or arbitrary scripts.
            uint oldFlags=line.flags;line.flags|=Line.ML_MONSTERSCANACTIVATE;
            bool activated=line.Activate(hunter,SideOf(line,hunter.Pos),use.Activation);
            line.flags=oldFlags;
            if(activated){use.Replays++;return true;}
        }
        return false;
    }
    bool SafeVisitedPosition(Actor hunter,Vector3 pos,double minimumDistance=256)
    {
        Vector3 old=hunter.Pos;
        hunter.SetOrigin(pos,false);
        if(abs(hunter.FloorZ-pos.Z)>64){hunter.SetOrigin(old,false);return false;}
        hunter.SetZ(hunter.FloorZ);
        bool safe=hunter.TestMobjLocation();
        for(int p=0;p<8;p++)if(playerInGame[p] && players[p].mo && players[p].mo.Distance3D(hunter)<minimumDistance)safe=false;
        if(!safe)hunter.SetOrigin(old,false);
        return safe;
    }
    bool Unstick(TuinEvilMarine hunter,Actor pawn)
    {
        if(!hunter || !pawn || Nodes.Size()==0)return false;
        hunter.RecoveryAttempts++;
        if(hunter.RecoveryAttempts>=5)return CloseRecovery(hunter,pawn);
        Vector3 old=hunter.Pos;
        // Prefer useful points toward the quarry, but only places players really visited.
        for(int attempt=0;attempt<48;attempt++)
        {
            int index=Random[TuinMarineRecovery](0,Nodes.Size()-1);
            Vector3 point=Nodes[index].Pos;double distance=(point-pawn.Pos).Length();
            if(distance<320 || distance>1600 || (point-old).Length()<128)continue;
            if(!SafeVisitedPosition(hunter,point))continue;
            hunter.Vel=(0,0,0);hunter.Path.Clear();hunter.PathAt=0;hunter.Repath=0;
            Actor.Spawn('TeleportFog',old,ALLOW_REPLACE);Actor.Spawn('TeleportFog',hunter.Pos,ALLOW_REPLACE);
            hunter.A_StartSound("misc/teleport",CHAN_BODY);return true;
        }
        return false;
    }
    bool CloseRecovery(TuinEvilMarine hunter,Actor pawn)
    {
        Vector3 old=hunter.Pos;
        // First prefer a visited point close enough to resume the fight.
        for(int i=int(Nodes.Size())-1;i>=0;i--)
        {
            double distance=(Nodes[i].Pos-pawn.Pos).Length();
            if(distance<128 || distance>384 || (Nodes[i].Pos-old).Length()<64)continue;
            if(!SafeVisitedPosition(hunter,Nodes[i].Pos,128))continue;
            if(!hunter.CheckSight(pawn)){hunter.SetOrigin(old,false);continue;}
            FinishRecovery(hunter,old);return true;
        }
        // Five failed recoveries justify a nearby safe landing, even off the old trail.
        for(int ring=0;ring<4;ring++)for(int n=0;n<16;n++)
        {
            double angle=pawn.Angle+180+n*22.5,radius=ring==0?256:ring==1?192:ring==2?128:96;
            Vector3 point=pawn.Pos+(cos(angle)*radius,sin(angle)*radius,0);
            if((point-old).Length()<64 || !SafeVisitedPosition(hunter,point,ring==3?96:128))continue;
            if(!hunter.CheckSight(pawn)){hunter.SetOrigin(old,false);continue;}
            FinishRecovery(hunter,old);return true;
        }
        return false;
    }
    void FinishRecovery(TuinEvilMarine hunter,Vector3 old)
    {
        hunter.Vel=(0,0,0);hunter.Path.Clear();hunter.PathAt=0;hunter.Repath=0;hunter.StuckTicks=0;
        Actor.Spawn('TeleportFog',old,ALLOW_REPLACE);Actor.Spawn('TeleportFog',hunter.Pos,ALLOW_REPLACE);
        hunter.A_StartSound("misc/teleport",CHAN_BODY);
    }
    bool SpawnOne(TuinRPGHandler h,Actor pawn,int safeDistance=320)
    {
        if(!pawn || Nodes.Size()==0 || LivingMarines()>=3)return false;
        Vector3 point=Nodes[Random[TuinMarineSpawn](0,Nodes.Size()-1)].Pos;
        double distance=(point-pawn.Pos).Length();if(distance<safeDistance+32 || distance>1800)return false;
        let marine=TuinEvilMarine(Actor.Spawn('TuinEvilMarine',point,NO_REPLACE));if(!marine)return false;
        marine.ClearCounters();
        if(!SafeVisitedPosition(marine,point,safeDistance)){marine.Destroy();return false;}
        marine.Quarry=pawn;marine.target=pawn;
        let md=h.GetMonsterData(marine);if(!md){h.InitializeMonster(marine);md=h.GetMonsterData(marine);}
        int progress=max(1,h.HighestActivePlayerLevel());
        if(md)
        {
            md.MonsterLevel=progress;md.MonsterRarity=3;md.OriginalMaxHealth=200;
            md.ScaledMaxHealth=HealthForLevel(progress);md.DamageMultiplier=1.+min(1.,progress*.02);
            md.AffixFlags=0;md.XPValue=150+progress*8;md.GeneratedName="EVIL MARINE / "..marine.ColorName();
            md.ResetSignatureAttack();marine.A_SetHealth(md.ScaledMaxHealth);marine.HealthRuleVersion=1;
        }
        Actor.Spawn('TeleportFog',marine.Pos,ALLOW_REPLACE);marine.A_StartSound("misc/teleport",CHAN_BODY);
        Spawned++;return true;
    }
    void Tick(TuinRPGHandler h)
    {
        if(level.time%4==0)for(int p=0;p<8;p++)if(playerInGame[p] && players[p].mo)Record(players[p].mo);
        if(!Initialized && level.time>=10)
        {
            Initialized=true;Baseline=level.total_monsters;
            if(level.time>35 && Reached(level.killed_monsters,Baseline))Checked=true;
        }
        if(!h.CVInt('tuin_director_enabled',1) && !ManualTest)return;
        Actor pawn;
        for(int p=0;p<8;p++)if(playerInGame[p] && players[p].mo && players[p].mo.Health>0){pawn=players[p].mo;break;}
        if(!pawn)return;
        if(!Checked && !ManualTest && Initialized && Reached(level.killed_monsters,Baseline))
        {
            if(Decide(level.killed_monsters,Random[TuinMarineAmbush](0,99),Random[TuinMarineAmbush](1,3)))
            {
                QueueAmbush(h,Pending);
            }
        }
        if(Pending<=0 || level.time<SpawnAt || level.time%7!=0)return;
        for(int n=0;n<4 && Pending>0 && Attempts<240;n++)
        {Attempts++;if(SpawnOne(h,pawn,Attempts>120?96:320))Pending--;}
        if(Attempts>=240)
        {
            if(ManualTest && Pending>0)Console.Printf("Marine test: no safe visited spawn point. Walk through a few rooms and try again.");
            Pending=0;
        }
        if(Pending==0)ManualTest=false;
    }
}

class TuinEvilMarine : ScriptedMarine
{
    int HealthRuleVersion;
    void ApplyCurrentHealthRule(TuinRPGHandler handler)
    {
        let md=handler.GetMonsterData(self);if(!md || HealthRuleVersion>0)return;
        int maximum=TuinMarinePursuit.HealthForLevel(handler.HighestActivePlayerLevel());
        int hp=max(1,int(Health*double(maximum)/max(1,md.ScaledMaxHealth)+.5));
        md.OriginalMaxHealth=200;md.ScaledMaxHealth=maximum;A_SetHealth(min(maximum,hp));HealthRuleVersion=1;
    }
    Actor Quarry;
    int Loadout,ColorChoice,FireCooldown,Repath,PathAt,UseCooldown,StuckTicks,RecoveryCooldown,RecoveryAttempts;
    Vector3 ProgressOrigin;
    int ProgressNode;
    double BestGoalDistance;
    Array<int> Path;
    clearscope String ColorName()
    {
        String names[4]={"GREEN","GRAY","BROWN","RED"};return names[clamp(ColorChoice,0,3)];
    }
    override void BeginPlay()
    {
        Super.BeginPlay();Loadout=Random[TuinMarineWeapon](0,2);ColorChoice=Random[TuinMarineColor](0,3);
        GiveInventoryType('TuinMarineTeamGuard');
        Translation=ColorChoice==0?0:Translate.MakeID(TRANSLATION_Standard,ColorChoice-1);
        SetWeapon(Loadout==0?WEAPON_Shotgun:Loadout==1?WEAPON_Chaingun:WEAPON_PlasmaRifle);
        ProgressOrigin=Pos;FireCooldown=35;
    }
    bool SquadInFiringLine()
    {
        if(!Quarry)return false;
        Vector3 delta=Quarry.Pos-Pos;FLineTraceData hit;
        LineTrace(AngleTo(Quarry,true),delta.Length(),-atan2(delta.Z,max(1.,delta.XY.Length())),TRF_SOLIDACTORS,0,0,0,hit);
        return hit.HitActor && hit.HitActor is 'TuinEvilMarine';
    }
    void SquadShot(bool shotgun,bool accurate=false)
    {
        if(!target || SquadInFiringLine())return;
        A_FaceTarget();A_StartSound(shotgun?"weapons/shotgf":"weapons/chngun",CHAN_WEAPON);
        double pitch=AimLineAttack(Angle,2048,target:target);
        for(int i=0;i<(shotgun?7:1);i++)
        {
            double spread=accurate?0:FRandom[TuinMarineGun](-5.625,5.625);
            LineAttack(Angle+spread,2048,pitch,5*Random[TuinMarineGun](1,3),'Hitscan','TuinMarinePuff');
        }
    }
    void SquadPlasma()
    {
        if(!target || SquadInFiringLine())return;
        A_FaceTarget();SpawnMissile(target,'TuinMarinePlasma');
    }
    bool MoveToward(Vector3 point,double speed)
    {
        Vector2 delta=point.XY-Pos.XY;if(delta.Length()<4)return false;
        double angle=VectorAngle(delta.X,delta.Y);
        for(int i=0;i<5;i++)
        {
            double offset=i==0?0:i==1?35:i==2?-35:i==3?70:-70;
            Vector2 step=AngleToVector(angle+offset,min(speed,delta.Length()));
            if(TryMove(Pos.XY+step,0))return true;
        }
        // Short player-like hops over low obstructions, with normal collision/gravity.
        if(Pos.Z<=FloorZ+.5 && StuckTicks>20 && StuckTicks%35==0)Vel.Z=7;
        return false;
    }
    override void Tick()
    {
        Super.Tick();if(Health<=0)return;
        let h=TuinRPGHandler(EventHandler.Find('TuinRPGHandler'));let routes=h?h.MarinePursuit:null;
        if(h && HealthRuleVersion==0)ApplyCurrentHealthRule(h);
        if(!Quarry || Quarry.Health<=0)
            for(int p=0;p<8;p++)if(playerInGame[p] && players[p].mo && players[p].mo.Health>0){Quarry=players[p].mo;break;}
        if(!Quarry || Quarry.Health<=0 || !routes)return;
        target=Quarry;threshold=100;Vel.X=Vel.Y=0;
        if(FireCooldown>0)FireCooldown--;if(UseCooldown>0)UseCooldown--;if(RecoveryCooldown>0)RecoveryCooldown--;
        bool visible=CheckSight(Quarry);double distance=Distance3D(Quarry);
        Vector3 goal=Quarry.Pos;int goalNode=-1;
        bool shooting=CurState && (CurState.InStateSequence(FindState('AttackShotgun')) ||
            CurState.InStateSequence(FindState('AttackChaingun')) || CurState.InStateSequence(FindState('AttackPlasma')));
        if(visible)
        {
            if(distance<1400)RecoveryAttempts=0;
            Angle=AngleTo(Quarry,true);
            if(distance>360)MoveToward(Quarry.Pos,7.5);
            else
            {
                double side=((level.time/45+ColorChoice)&1)?90:-90;
                Vector3 strafe=Pos+(cos(Angle+side)*24,sin(Angle+side)*24,0);MoveToward(strafe,4.5);
            }
            if(!shooting && FireCooldown<=0 && distance<1400 && !SquadInFiringLine())
            {
                SetState(Loadout==0?FindState('AttackShotgun'):Loadout==1?FindState('AttackChaingun'):FindState('AttackPlasma'));
                FireCooldown=Loadout==0?45:Loadout==1?32:42;
            }
        }
        else
        {
            if(--Repath<=0 || PathAt>=int(Path.Size()))
            {routes.Plan(self,Quarry,Path);PathAt=0;Repath=35;}
            bool teleported=false;
            while(PathAt<int(Path.Size()))
            {
                if(PathAt+1<int(Path.Size()) && routes.HasTeleportEdge(Path[PathAt],Path[PathAt+1]))
                {
                    if(routes.FollowTeleport(self,Path[PathAt],Path[PathAt+1]))teleported=true;
                    break;
                }
                if((routes.Nodes[Path[PathAt]].Pos-Pos).Length()>=32)break;
                PathAt++;
            }
            if(teleported)return;
            if(PathAt<int(Path.Size()))
            {goalNode=Path[PathAt]+1;goal=routes.Nodes[Path[PathAt]].Pos;MoveToward(goal,8.5);}
            else MoveToward(Quarry.Pos,7);
        }
        if(!visible && StuckTicks>=12 && UseCooldown<=0)
        {
            if(routes.UseNearby(self))UseCooldown=105;
            else if(BlockingLine && TuinMarinePursuit.NavigationSpecial(BlockingLine.special))
            {CheckMonsterUseSpecials(BlockingLine);UseCooldown=35;}
            else UseCooldown=17;
        }
        double remaining=(goal-Pos).Length();
        if(visible){StuckTicks=0;ProgressNode=0;}
        else if(goalNode!=ProgressNode || remaining<BestGoalDistance-8)
        {ProgressNode=goalNode;BestGoalDistance=remaining;ProgressOrigin=Pos;StuckTicks=0;}
        else StuckTicks++;
        if(StuckTicks>=210 && RecoveryCooldown<=0)
        {
            if(routes.Unstick(self,Quarry)){ProgressOrigin=Pos;StuckTicks=0;}
            RecoveryCooldown=350;
        }
    }
    Default
    {
        Health 200;Speed 8;Radius 16;Height 56;PainChance 32;Mass 150;
        Tag "Evil Marine";Species "TuinEvilMarine";
        +CANUSEWALLS +CANPUSHWALLS +CANJUMP +INTERPOLATEANGLES
        -FRIENDLY -COUNTKILL
    }
    States
    {
    Spawn: PLAY A 1; Goto See;
    See: PLAY ABCD 3; Loop;
    AttackShotgun:
        PLAY E 3 A_FaceTarget;
        PLAY F 1 Bright {SquadShot(true);}
        PLAY E 8;Goto See;
    AttackChaingun:
        PLAY E 2 A_FaceTarget;
        PLAY F 1 Bright {SquadShot(false,true);}
        PLAY E 2;
        PLAY F 1 Bright {SquadShot(false);}
        PLAY E 2;
        PLAY F 1 Bright {SquadShot(false);}
        PLAY E 5;Goto See;
    AttackPlasma:
        PLAY E 3 A_FaceTarget;
        PLAY F 1 Bright {SquadPlasma();}
        PLAY E 3;
        PLAY F 1 Bright {SquadPlasma();}
        PLAY E 3;
        PLAY F 1 Bright {SquadPlasma();}
        PLAY E 5;Goto See;
    }
}
class TuinMarinePuff : BulletPuff
{
    Default { +MTHRUSPECIES }
}
class TuinMarinePlasma : PlasmaBall
{
    Default { +MTHRUSPECIES }
}
class TuinMarineTeamGuard : Inventory
{
    override void ModifyDamage(int damage,Name type,out int newdamage,bool passive,Actor inflictor,Actor source,int flags)
    {
        if(passive && ((source is 'TuinEvilMarine') || (inflictor && inflictor.target is 'TuinEvilMarine')))
            newdamage=0;
    }
    Default { Inventory.MaxAmount 1; +INVENTORY.UNDROPPABLE +INVENTORY.KEEPDEPLETED }
}
