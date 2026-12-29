// Map-local, serialized director state. Reinforcements never advance kill checkpoints.
class TuinAmmoWaves : Object play
{
    int Baseline,Checkpoint,Wave,WaveCount,Owner,StartAt,Attempts;
    bool Spawning,BudgetInitialized;
    int WavesCommitted;
    Array<int> Pending,PendingOwners;
    Array<Actor> Members;
    int ClearStart;
    String ClearDetail;
    clearscope int LivingCount() const
    {
        int living=0;
        for(int i=0;i<int(Members.Size());i++)
            if(Members[i] && Members[i].Health>0)living++;
        return living;
    }
    Vector3 Trail[64];
    int TrailOwner[64],TrailCount,TrailHead;

    void InitializeBudget()
    {
        if(BudgetInitialized)return;
        BudgetInitialized=true;
        // Old saves may already hold five waves per checkpoint. Keep the active
        // fight, but trim future waves to the new map budget when they resume.
        WavesCommitted=min(3,max(WaveCount,Wave));
        if(WaveCount>0)WaveCount=max(Wave,min(3,WaveCount));
        for(int i=0;i<int(Pending.Size());)
        {
            int allowed=min(Pending[i],max(0,3-WavesCommitted));
            if(allowed<=0){Pending.Delete(i);PendingOwners.Delete(i);continue;}
            Pending[i]=allowed;WavesCommitted+=allowed;i++;
        }
    }
    void QueueWaves(int full,int owner)
    {
        InitializeBudget();
        int allowed=min(full,max(0,3-WavesCommitted));
        if(allowed>0){Pending.Push(allowed);PendingOwners.Push(owner);WavesCommitted+=allowed;}
    }

    static bool Reached(int checkpoint,int killed,int total)
    {
        if(total<=0 || checkpoint<0 || checkpoint>=3)return false;
        int thresholds[3]={25,50,75};
        return killed*100>=total*thresholds[checkpoint];
    }

    static int FullPools(Actor pawn)
    {
        if(!pawn)return 0;
        Array<Inventory> counted;
        for(Inventory item=pawn.Inv;item;item=item.Inv)
        {
            let weapon=Weapon(item);
            if(!weapon || weapon.Amount<=0)continue;
            for(int slot=0;slot<2;slot++)
            {
                class<Ammo> kind=slot?weapon.AmmoType2:weapon.AmmoType1;
                if(!kind)continue;
                let ammo=pawn.FindInventory(kind);
                if(!ammo || ammo.MaxAmount<=0 || ammo.Amount<ammo.MaxAmount)continue;
                bool duplicate=false;
                for(int i=0;i<int(counted.Size());i++)if(counted[i]==ammo)duplicate=true;
                if(!duplicate)counted.Push(ammo);
            }
        }
        return min(5,int(counted.Size()));
    }
    void PrepareWave()
    {
        StartAt=level.time;
        Attempts=0;Spawning=true;Members.Clear();
    }
    bool SpawnMember(TuinRPGHandler h,Actor pawn)
    {
        Vector3 pos=pawn.Pos;
        bool useTrail=TrailCount>0 && Attempts%4!=0;
        if(useTrail)
        {
            int index=Random[TuinAmmoWave](0,TrailCount-1);
            double dist=(Trail[index]-pawn.Pos).Length();
            useTrail=TrailOwner[index]==Owner && dist>=160 && dist<=1296;
            if(useTrail)pos=Trail[index];
        }
        double angle=Random[TuinAmmoWave](0,359);
        double radius=useTrail?Random[TuinAmmoWave](0,96):Random[TuinAmmoWave](280,560);
        pos.X+=cos(angle)*radius;pos.Y+=sin(angle)*radius;
        if((pos-pawn.Pos).Length()<256)return false;
        class<Actor> kinds[6]={'ZombieMan','ShotgunGuy','DoomImp','Demon','Spectre','Cacodemon'};
        Actor monster=Actor.Spawn(kinds[Random[TuinAmmoWave](0,5)],pos,ALLOW_REPLACE);
        if(!monster)return false;
        monster.ClearCounters();
        monster.SetOrigin((monster.Pos.X,monster.Pos.Y,monster.FloorZ),false);
        bool safe=monster.bISMONSTER && !monster.bFRIENDLY && monster.Health>0 &&
            monster.TestMobjLocation() && abs(monster.Pos.Z-pos.Z)<64 &&
            pawn.Distance3D(monster)<=1200 && pawn.CheckSight(monster);
        for(int p=0;p<8;p++)if(playerInGame[p] && players[p].mo && players[p].mo.Distance3D(monster)<256)safe=false;
        if(!safe){monster.Destroy();return false;}
        if(!h.GetMonsterData(monster))h.InitializeMonster(monster);
        monster.bDORMANT=false;monster.bAMBUSH=false;monster.Target=pawn;
        if(monster.SeeState)monster.SetState(monster.SeeState);
        Actor.Spawn('TeleportFog',monster.Pos,ALLOW_REPLACE);
        Members.Push(monster);
        return true;
    }
    void Tick(TuinRPGHandler h)
    {
        if(!h.CVInt('tuin_director_enabled',1))return;
        if(level.time<10)return;
        InitializeBudget();
        if(Baseline==0)
        {
            Baseline=level.total_monsters;
            // Loading a pre-feature save must not replay already-passed milestones.
            if(level.time>35 && Baseline>0)
            {
                while(Reached(Checkpoint,level.killed_monsters,Baseline))Checkpoint++;
            }
        }
        if(level.time%35==0)
            for(int p=0;p<8;p++)if(playerInGame[p] && players[p].mo && players[p].mo.Health>0)
            {
                // Standing still must not erase all the useful places behind you.
                int previous=(TrailHead+63)%64;
                if(TrailCount>0 && TrailOwner[previous]==p && (players[p].mo.Pos-Trail[previous]).Length()<96)continue;
                Trail[TrailHead]=players[p].mo.Pos;TrailOwner[TrailHead]=p;
                TrailHead=(TrailHead+1)%64;TrailCount=min(64,TrailCount+1);
            }
        while(Reached(Checkpoint,level.killed_monsters,Baseline))
        {
            Checkpoint++;
            int full=0,owner=0;
            for(int p=0;p<8;p++)if(playerInGame[p] && players[p].mo && players[p].mo.Health>0)
            {
                int pools=FullPools(players[p].mo);
                if(pools>full){full=pools;owner=p;}
            }
            // A map-wide budget prevents three checkpoints from piling up fifteen waves.
            // Count queued and completed waves too, so clearing one never refills the budget.
            QueueWaves(full,owner);
        }
        if(WaveCount==0)
        {
            if(Pending.Size()==0)return;
            WaveCount=Pending[0];Owner=PendingOwners[0];Pending.Delete(0);PendingOwners.Delete(0);
            Wave=1;PrepareWave();return;
        }
        Actor pawn=playerInGame[Owner]?players[Owner].mo:null;
        if(!pawn || pawn.Health<=0)return;
        if(level.time<StartAt)return;
        if(Spawning)
        {
            // Wait for a free banner slot. Only promise a wave once a real
            // enemy has landed, then give three seconds before the main group.
            if(Members.Size()==0)
            {
                if(h.NextBannerSlot()>level.time+1)return;
                for(int n=0;n<4;n++)
                {
                    Attempts++;
                    if(!SpawnMember(h,pawn))continue;
                    h.WaveBannerStart=level.time+1;
                    h.WaveBannerDetail=String.Format("WAVE %d / %d - CLEAR THE WAVE TO ADVANCE",Wave,WaveCount);
                    StartAt=h.WaveBannerStart+105;
                    Attempts=0;
                    return;
                }
                // Retry in small batches as the player moves through tight rooms.
                if(Attempts>=240){Spawning=false;WaveCount=0;return;}
                StartAt=level.time+18;
                return;
            }
            // Bounded work per tick; never force a spawn into a blocked room.
            for(int n=0;n<4 && Members.Size()<10 && Attempts<160;n++)
            {Attempts++;SpawnMember(h,pawn);}
            if(Members.Size()<10 && Attempts<160)return;
            Spawning=false;
        }
        if(LivingCount()>0)return;
        if(Members.Size()>0)
        {
            ClearStart=h.NextBannerSlot();
            ClearDetail=String.Format("WAVE %d / %d  -  %d DEFEATED",Wave,WaveCount,Members.Size());
        }
        if(Wave>=WaveCount){WaveCount=0;Members.Clear();return;}
        Wave++;PrepareWave();
    }
}
