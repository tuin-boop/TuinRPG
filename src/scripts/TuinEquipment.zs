// BasicArmor resolves ArmorType as an actor class when applying damage factors.
// Keep this class name stable: equipped armor in existing saves references it.
class TuinGearArmor : BasicArmorPickup
{
}

// Equipment is carried by one persistent inventory token, with one item per slot.
class TuinEquipment : Inventory
{
    int Kind[4],Durability[4],Maximum[4],Rarity[4];
    double BastionReduction;
    int LastHurt,ShieldReady,BastionUntil,BastionReady,PhantomUntil;
    int DuelStacks,DuelTime,HealClock,CoinRemainder,AmmoRemainder;
    Actor DuelTarget;
    double AppliedSpeed;
    bool SavedThrust,ThrustChanged;
    double AppliedMass;
    bool LastNearAmmo;
    String ClockMap;
    TuinGearDrop Focus,HoldTarget;
    int Hold;
    bool Consumed;
    Array<Inventory> AmmoItems;
    Array<int> AmmoAmounts;

    clearscope static TuinEquipment Get(Actor pawn)
    {return pawn?TuinEquipment(pawn.FindInventory('TuinEquipment')):null;}
    static TuinEquipment Ensure(Actor pawn)
    {
        if(!pawn)return null;
        let gear=Get(pawn);
        if(!gear)gear=TuinEquipment(pawn.GiveInventoryType('TuinEquipment'));
        return gear;
    }
    clearscope bool Active(int slot,int type)
    {
        if(Kind[slot]!=type || Durability[slot]<=0)return false;
        if(slot==0)
        {
            let armor=Owner?BasicArmor(Owner.FindInventory('BasicArmor')):null;
            return armor && armor.Amount>0 && armor.ArmorType=='TuinGearArmor';
        }
        return true;
    }
    clearscope static String ItemName(int slot,int type)
    {
        if(type<=0)return "EMPTY";
        if(type==21)return "STANDARD ARMOR";
        if(slot==0)
        {
            String names[20]={"GUARDIAN","MEDIC","INFERNO","HAZMAT","BLASTGUARD","STORMPLATE","THORNS","VAMPIRE","SCAVENGER","PROSPECTOR","PHANTOM","JUGGERNAUT","BERSERKER","FROSTGUARD","SECOND CHANCE","MENDER","HUNTER","DUELIST","AEGIS","LAST BASTION"};
            return names[clamp(type-1,0,19)].." ARMOR";
        }
        String boots[6]={"SPRINTER BOOTS","BULWARK BOOTS","MEDIC BOOTS","FORTUNE BOOTS","PHANTOM BOOTS","HAZMAT BOOTS"};
        String gloves[6]={"ASSAULT GLOVES","MARKSMAN GLOVES","MENDER GLOVES","PROSPECTOR GLOVES","DUELIST GLOVES","SCAVENGER GLOVES"};
        String helmets[6]={"SENTINEL HELMET","STORMGUARD HELMET","MEDIC HELMET","PROSPECTOR HELMET","PHANTOM HELMET","HAZMAT HELMET"};
        return slot==1?boots[clamp(type-1,0,5)]:slot==2?gloves[clamp(type-1,0,5)]:helmets[clamp(type-1,0,5)];
    }
    clearscope static String TierName(int rarity)
    {
        String names[5]={"NORMAL","RARE","EPIC","LEGENDARY","GODLY"};
        return names[clamp(rarity,0,4)];
    }
    clearscope static double Power(int rarity)
    {double values[5]={1.,1.2,1.4,1.7,2.};return values[clamp(rarity,0,4)];}
    clearscope static int Value(int value,int rarity)
    {return int(value*Power(rarity)+.5);}
    clearscope static int Interval(int seconds,int rarity)
    {return max(1,int(seconds/Power(rarity)));}
    clearscope static int Quality(int rarity)
    {int quality[5]={0,2,5,4,6};return quality[clamp(rarity,0,4)];}
    clearscope static int Ink(int rarity)
    {int inks[5]={Font.CR_WHITE,Font.CR_LIGHTBLUE,Font.CR_PURPLE,Font.CR_GOLD,Font.CR_CYAN};return inks[clamp(rarity,0,4)];}
    static int RollRarity()
    {
        int roll=Random[TuinGearRarity](0,99);
        return roll<60?0:roll<85?1:roll<95?2:roll<99?3:4;
    }
    clearscope static int TierMaximum(int basePoints,int rarity)
    {double values[5]={1.,1.25,1.5,1.85,2.25};return int(basePoints*values[clamp(rarity,0,4)]+.5);}
    clearscope static String FullName(int slot,int type,int rarity)
    {
        if(type<=0 || type==21 || rarity==0)return ItemName(slot,type);
        if(rarity<4)
        {
            String prefix[4]={"","RUNEBOUND ","HELLFORGED ","ASCENDANT "};
            return prefix[clamp(rarity,0,3)]..ItemName(slot,type);
        }
        String armor[20]={"THE GATEKEEPER'S VOW","HEART OF EDEN","CROWN OF CINDERS","THE PLAGUE EATER","SIEGEBREAKER","HEAVEN'S CIRCUIT","THE CRIMSON REBUKE","BLOOD OF THE IMMORTAL","THE ENDLESS ARSENAL","MIDAS' COVENANT","VEIL OF THE FORGOTTEN","THE WORLD ANCHOR","WRATH INCARNATE","WINTER'S REPRISAL","DEATH'S LAST REFUSAL","THE UNBROKEN","THE FIRST RECKONING","THE PERFECT RIVAL","AEGIS ETERNAL","THE FINAL FORTRESS"};
        String boots[6]={"HELL'S HORIZON","ROOTS OF THE TITAN","THE PILGRIM'S MERCY","STREETS OF GOLD","STEPS BEYOND DEATH","THE UNTAINTED PATH"};
        String gloves[6]={"HANDS OF OBLIVION","THE PERFECT SHOT","THE LIFEGIVER'S TOUCH","THE GOLDEN GRASP","THE RIVAL'S OATH","THE INFINITE CHAMBER"};
        String helmets[6]={"THE LAST WATCH","MIND OF THUNDER","CROWN OF REBIRTH","THE KING'S RANSOM","THOUGHTS BEYOND DEATH","BREATH OF EDEN"};
        return slot==0?armor[clamp(type-1,0,19)]:slot==1?boots[clamp(type-1,0,5)]:slot==2?gloves[clamp(type-1,0,5)]:helmets[clamp(type-1,0,5)];
    }
    clearscope static String Signature(int slot,int rarity)
    {
        if(rarity<=0)return "";
        return slot==0?String.Format("RUNEGUARD: %d%% less incoming damage.",rarity*2):
            slot==1?String.Format("HELLSTRIDE: +%d%% movement speed.",rarity*3):
            slot==2?String.Format("WARHAND: +%d%% weapon damage.",rarity*2):
            String.Format("IRON WILL: %d%% less incoming damage.",rarity*2);
    }
    clearscope static String Effect(int slot,int type,int rarity=0)
    {
        if(type<=0)return "Find equipment and hold Use for 3 seconds to equip it.";
        if(type==21)return "Standard armor protection; no special effect.";
        if(slot==0)switch(type)
        {
        case 1:return String.Format("%d%% less frontal attack damage.",Value(15,rarity));
        case 2:return String.Format("Regenerate 1 health every %ds.",Interval(5,rarity));
        case 3:return String.Format("%d%% less fire damage.",min(75,Value(35,rarity)));
        case 4:return String.Format("%d%% less poison damage.",min(75,Value(50,rarity)));
        case 5:return String.Format("%d%% less explosive damage.",Value(25,rarity));
        case 6:return String.Format("%d%% less energy-projectile damage.",Value(25,rarity));
        case 7:return String.Format("Reflect %d%% of nearby melee damage.",Value(20,rarity));
        case 8:return String.Format("Kills restore %d health.",Value(2,rarity));
        case 9:return String.Format("Ammo pickups give %d%% extra ammunition.",Value(10,rarity));
        case 10:return String.Format("Coin pickups give %d%% extra coins.",Value(15,rarity));
        case 11:return String.Format("After damage: +%d%% speed for %.1fs.",Value(15,rarity),3*Power(rarity));
        case 12:return "Immune to damage knockback.";
        case 13:return String.Format("Below 30%% health: +%d%% damage.",Value(15,rarity));
        case 14:return String.Format("Melee attackers slowed for %.1fs.",2*Power(rarity));
        case 15:return "Survive one fatal hit. Armor shatters when used.";
        case 16:return String.Format("After %ds safe: repair %d armor/sec, up to %d.",Interval(8,rarity),Value(1,rarity),Value(50,rarity));
        case 17:return String.Format("+%d%% damage against full-health enemies.",Value(15,rarity));
        case 18:return String.Format("Repeat hits: +%.1f%%, max %.1f%%; resets after 3s.",2*Power(rarity),10*Power(rarity));
        case 19:return String.Format("Shield absorbs %d damage; recharges every %ds.",Value(15,rarity),Interval(20,rarity));
        case 20:return String.Format("Armor breaks: %d%% protection for %.1fs; %ds cooldown.",Value(25,rarity),4*Power(rarity),Interval(60,rarity));
        }
        if(slot==1)switch(type)
        {
        case 1:return String.Format("+%d%% movement speed.",Value(10,rarity));
        case 2:return String.Format("%d%% less damage knockback.",int(100*(1-1/(1+Power(rarity)))+.5));
        case 3:return String.Format("Regenerate 1 health every %ds.",Interval(10,rarity));
        case 4:return String.Format("Coin pickups give %d%% extra coins.",Value(5,rarity));
        case 5:return String.Format("After damage: +%d%% speed for %.1fs.",Value(20,rarity),2*Power(rarity));
        case 6:return String.Format("%d%% less poison damage.",Value(20,rarity));
        }
        if(slot==3)switch(type)
        {
        case 1:return String.Format("%d%% less incoming damage.",Value(5,rarity));
        case 2:return String.Format("%d%% less energy-projectile damage.",Value(15,rarity));
        case 3:return String.Format("Regenerate 1 health every %ds.",Interval(10,rarity));
        case 4:return String.Format("Coin pickups give %d%% extra coins.",Value(5,rarity));
        case 5:return String.Format("+%d%% movement speed.",Value(5,rarity));
        default:return String.Format("%d%% less poison damage.",Value(15,rarity));
        }
        switch(type)
        {
        case 1:return String.Format("+%d%% weapon damage.",Value(5,rarity));
        case 2:return String.Format("+%d%% damage against full-health enemies.",Value(10,rarity));
        case 3:return String.Format("Kills restore %d health.",Value(1,rarity));
        case 4:return String.Format("Coin pickups give %d%% extra coins.",Value(10,rarity));
        case 5:return String.Format("Repeat hits: +%.1f%%, max %.1f%%; resets after 3s.",2*Power(rarity),10*Power(rarity));
        default:return String.Format("Ammo pickups give %d%% extra ammunition.",Value(5,rarity));
        }
    }
    clearscope static Color Tint(int slot,int type)
    {
        Color colors[20]={Color(90,150,210),Color(100,255,170),Color(255,110,15),Color(170,255,35),Color(255,175,25),Color(20,130,255),Color(195,25,60),Color(125,20,45),Color(175,110,50),Color(255,220,35),Color(150,105,185),Color(65,80,95),Color(255,35,25),Color(120,235,255),Color(255,255,255),Color(30,170,155),Color(35,115,55),Color(130,40,230),Color(255,155,210),Color(55,45,140)};
        int selected[6]={12,5,16,9,17,13};
        return colors[slot==0?clamp(type-1,0,19):selected[clamp(type-1,0,5)]];
    }
    static int RollArmor()
    {
        int type=Random[TuinGear](1,20);
        if(type==15 && Random[TuinGear](0,3)!=0)type=1;
        return type;
    }
    void Equip(TuinGearDrop drop)
    {
        if(!Owner || !drop)return;
        int slot=drop.Slot;
        int old=Kind[slot],remaining=Durability[slot],previousMax=Maximum[slot];
        double oldProtection=ArmorProtection();
        if(slot==0)
        {
            let armor=BasicArmor(Owner.FindInventory('BasicArmor'));
            remaining=armor?armor.Amount:0;
            if(!armor)armor=BasicArmor(Owner.GiveInventoryType('BasicArmor'));
            if(!armor)return;
            // Preserve ordinary armor too when replacing it.
            if(old==0 && remaining>0){old=21;previousMax=remaining;}
            armor.Amount=drop.Durability;armor.MaxAmount=drop.Maximum;
            armor.SavePercent=drop.Protection;armor.ActualSaveAmount=drop.Maximum;
            armor.ArmorType='TuinGearArmor';
            armor.Icon=TexMan.CheckForTexture("ARM1A0",TexMan.Type_Any);
        }
        if(old>0 && remaining>0)
        {
            let previous=TuinGearDrop(Actor.Spawn('TuinGearDrop',Owner.Pos+(0,0,8),NO_REPLACE));
            if(previous)
            {
                previous.Slot=slot;previous.Kind=old;previous.Durability=remaining;previous.Maximum=previousMax;
                previous.Rarity=Rarity[slot];
                previous.Protection=slot==0?oldProtection:0;
                previous.ReadyAt=level.time+35;previous.Configure();
                previous.Vel=(cos(Owner.Angle+90)*3,sin(Owner.Angle+90)*3,2);
            }
        }
        Kind[slot]=drop.Kind;Durability[slot]=drop.Durability;Maximum[slot]=drop.Maximum;
        Rarity[slot]=clamp(drop.Rarity,0,4);
        if(slot==0 && Kind[0]==19)ShieldReady=max(ShieldReady,level.time+Interval(20,Rarity[0])*35);
        DuelStacks=0;DuelTarget=null;
        Owner.A_Log("EQUIPPED "..TierName(Rarity[slot]).." "..FullName(slot,Kind[slot],Rarity[slot]).." - "..Effect(slot,Kind[slot],Rarity[slot]));
        Owner.A_StartSound("misc/i_pkup",CHAN_ITEM);
        drop.Destroy();Focus=null;HoldTarget=null;
    }
    double ArmorProtection()
    {let armor=Owner?BasicArmor(Owner.FindInventory('BasicArmor')):null;return armor?armor.SavePercent:.33335;}
    void Hurt(int damage)
    {
        LastHurt=level.time;PhantomUntil=level.time+Value(3*35,Rarity[0]);
        for(int i=1;i<4;i++)Durability[i]=max(0,Durability[i]-max(1,(damage+3)/4));
        if(Active(0,11))TuinBonusFeedback.Show(Owner,"gear_speed",ItemName(0,11),Value(15,Rarity[0]),"% SPEED",Value(3*35,Rarity[0]),true);
        if(Active(1,5))TuinBonusFeedback.Show(Owner,"boot_speed",ItemName(1,5),Value(20,Rarity[1]),"% SPEED",Value(70,Rarity[1]),true);
    }
    static int Defend(Actor pawn,int damage,Name type,int flags,Actor inflictor,Actor source)
    {
        let g=Get(pawn);
        if(!g || damage<=0 || (flags & DMG_FORCED) || type=='Telefrag' || type=='Exit')return damage;
        bool armor=g.Kind[0]>0 && g.Active(0,g.Kind[0]);
        String label=String.Format("%s %s",type,inflictor?inflictor.GetClassName():'None').MakeLower();
        bool poison=label.IndexOf("poison")>=0;
        bool fire=type=='Fire' || label.IndexOf("burn")>=0 || label.IndexOf("flame")>=0;
        bool blast=label.IndexOf("rocket")>=0 || label.IndexOf("explos")>=0 || label.IndexOf("grenade")>=0;
        bool energy=label.IndexOf("plasma")>=0 || label.IndexOf("bfg")>=0 || label.IndexOf("laser")>=0 || type=='Electric';
        bool melee=source && source!=pawn && source.Distance3D(pawn)<96 && (!inflictor || inflictor==source);
        double factor=1;
        int tier=clamp(g.Rarity[0],0,4);
        if(armor)
        {
            factor*=1-tier*.02;
            if(g.Kind[0]==1 && source && abs(Actor.deltaangle(pawn.Angle,pawn.AngleTo(source,true)))<=60)factor*=1-Value(15,tier)*.01;
            if(g.Kind[0]==3 && fire)factor*=1-min(75,Value(35,tier))*.01;
            if(g.Kind[0]==4 && poison)factor*=1-min(75,Value(50,tier))*.01;
            if(g.Kind[0]==5 && blast)factor*=1-Value(25,tier)*.01;
            if(g.Kind[0]==6 && energy)factor*=1-Value(25,tier)*.01;
            if(g.Kind[0]==7 && melee && type!='TuinThorns')
            {source.DamageMobj(pawn,pawn,max(1,int(damage*.20*Power(tier)+.5)),'TuinThorns');
                TuinBonusFeedback.Show(pawn,"gear_reflect","THORNS",Value(20,tier),"% REFLECT");}
            if(g.Kind[0]==14 && melee)
            {
                let slow=TuinGearSlow(source.GiveInventoryType('TuinGearSlow'));
                if(slow)slow.TimeLeft=Value(70,tier);
                TuinBonusFeedback.Show(pawn,"gear_frost","FROSTGUARD",35,"% SLOW",70,true,false,"ATTACKER SLOWED");
            }
            if(g.Kind[0]==19 && level.time>=g.ShieldReady)
            {TuinBonusFeedback.Show(pawn,"gear_shield","AEGIS",min(damage,Value(15,tier)),"BLOCKED",70,true);
                damage=max(0,damage-Value(15,tier));g.ShieldReady=level.time+Interval(20,tier)*35;}
        }
        if(g.Active(1,6) && poison)factor*=1-Value(20,g.Rarity[1])*.01;
        if(g.Kind[3]>0 && g.Durability[3]>0)
        {
            factor*=1-clamp(g.Rarity[3],0,4)*.02;
            if(g.Active(3,1))factor*=1-Value(5,g.Rarity[3])*.01;
            if(g.Active(3,2) && energy)factor*=1-Value(15,g.Rarity[3])*.01;
            if(g.Active(3,6) && poison)factor*=1-Value(15,g.Rarity[3])*.01;
        }
        if(level.time<g.BastionUntil)factor*=1-max(.25,g.BastionReduction);
        if(factor<1.)TuinBonusFeedback.Show(pawn,"gear_resist","EQUIPMENT",int((1-factor)*100+.5),"% RESIST");
        damage=int(damage*factor+.5);
        if(armor && g.Kind[0]==15)
        {
            let protection=BasicArmor(pawn.FindInventory('BasicArmor'));
            int saved=protection?min(protection.Amount,int(damage*protection.SavePercent)):0;
            if(damage-saved>=pawn.Health && pawn.Health>0)
            {
                // Remove the armor so the final hit leaves exactly one health.
                if(protection)protection.Amount=0;
                damage=max(0,pawn.Health-1);g.Durability[0]=0;g.Kind[0]=0;
                pawn.A_Log("SECOND CHANCE - ARMOR SHATTERED");
                TuinBonusFeedback.Show(pawn,"saved","SECOND CHANCE",1,"HP SAVED",105,true);
            }
        }
        return damage;
    }
    static int Attack(Actor source,Actor target,int damage)
    {
        let handler=TuinRPGHandler(EventHandler.Find('TuinRPGHandler'));
        if(handler && handler.ApplyingBonusDamage)return damage;
        let g=Get(source);if(!g || !target)return damage;
        let md=TuinRPGHandler.GetMonsterData(target);
        bool full=md && target.Health>=md.ScaledMaxHealth;
        double factor=1;
        if(g.Kind[2]>0 && g.Durability[2]>0)factor+=clamp(g.Rarity[2],0,4)*.02;
        if(g.Active(0,13) && source.Health*100<source.GetMaxHealth(true)*30)factor+=Value(15,g.Rarity[0])*.01;
        if(g.Active(0,17) && full)factor+=Value(15,g.Rarity[0])*.01;
        if(g.Active(2,1))factor+=Value(5,g.Rarity[2])*.01;
        if(g.Active(2,2) && full)factor+=Value(10,g.Rarity[2])*.01;
        if(g.Active(0,18) || g.Active(2,5))
        {
            if(g.DuelTarget!=target || level.time-g.DuelTime>=105){g.DuelTarget=target;g.DuelStacks=0;}
            else if(g.DuelTime!=level.time)g.DuelStacks=min(5,g.DuelStacks+1);
            int duelTier=max(g.Active(0,18)?g.Rarity[0]:0,g.Active(2,5)?g.Rarity[2]:0);
            g.DuelTime=level.time;factor+=g.DuelStacks*.02*Power(duelTier);
            TuinBonusFeedback.Show(source,"gear_duel","GEAR DUELIST",int(g.DuelStacks*2*Power(duelTier)+.5),"% DMG",70,false,false,"ALL WEAPONS");
        }
        if(g.Active(0,13) && source.Health*100<source.GetMaxHealth(true)*30)
            TuinBonusFeedback.Show(source,"gear_berserk","BERSERKER ARMOR",Value(15,g.Rarity[0]),"% DMG",70,false,false,"ALL WEAPONS");
        if(full && (g.Active(0,17) || g.Active(2,2)))
            TuinBonusFeedback.Show(source,"gear_hunt","HUNTER",(g.Active(0,17)?Value(15,g.Rarity[0]):0)+(g.Active(2,2)?Value(10,g.Rarity[2]):0),"% DMG",70,false,false,"ALL WEAPONS");
        return max(1,int(damage*factor+.5));
    }
    static void Kill(Actor source)
    {
        let g=Get(source);if(!g || source.Health<=0)return;
        int before=source.Health;
        int heal=(g.Active(0,8)?Value(2,g.Rarity[0]):0)+(g.Active(2,3)?Value(1,g.Rarity[2]):0);
        if(heal>0 && source.Health<source.GetMaxHealth(true))source.GiveBody(heal,source.GetMaxHealth(true));
        TuinBonusFeedback.Show(source,"gear_kill_heal","VAMPIRIC GEAR",source.Health-before,"HP",70,true,true);
    }
    static int Coins(Actor pawn,int amount)
    {
        let g=Get(pawn);if(!g)return amount;
        int percent=(g.Active(0,10)?Value(15,g.Rarity[0]):0)+(g.Active(1,4)?Value(5,g.Rarity[1]):0)+(g.Active(2,4)?Value(10,g.Rarity[2]):0)+(g.Active(3,4)?Value(5,g.Rarity[3]):0);
        int value=amount*percent+g.CoinRemainder;g.CoinRemainder=value%100;
        TuinBonusFeedback.Show(pawn,"gear_coins","PROSPECTOR",value/100,"COINS",70,true,true);
        return amount+value/100;
    }
    void CheckAmmoPickups()
    {
        // Observe actual positive changes only while touching an ammo pickup.
        // This excludes shops, regeneration, cheats, and firing refunds.
        int percent=(Active(0,9)?Value(10,Rarity[0]):0)+(Active(2,6)?Value(5,Rarity[2]):0);
        bool nearby=false;
        if(percent>0)
        {
            let it=ThinkerIterator.Create('Ammo');Inventory item;
            while((item=Inventory(it.Next())))if(!item.Owner && Owner.Distance3D(item)<64){nearby=true;break;}
        }
        for(Inventory item=Owner.Inv;item;item=item.Inv)
        {
            if(!(item is 'Ammo'))continue;
            int index=-1;
            for(int i=0;i<int(AmmoItems.Size());i++)if(AmmoItems[i]==item){index=i;break;}
            if(index<0){AmmoItems.Push(item);AmmoAmounts.Push(item.Amount);continue;}
            int gained=max(0,item.Amount-AmmoAmounts[index]);
            if((nearby || LastNearAmmo) && gained>0)
            {
                int bonus=gained*percent+AmmoRemainder;AmmoRemainder=bonus%100;
                item.Amount=min(item.MaxAmount,item.Amount+bonus/100);
                TuinBonusFeedback.Show(Owner,"gear_ammo","SCAVENGER",max(0,item.Amount-AmmoAmounts[index]-gained),"AMMO",70,true,true);
            }
            AmmoAmounts[index]=item.Amount;
        }
        LastNearAmmo=nearby;
    }
    void PollUse(bool down,bool blocked)
    {
        if(!down){Hold=0;HoldTarget=null;Consumed=false;}
        Focus=null;
        double closest=128;
        let it=ThinkerIterator.Create('TuinGearDrop');TuinGearDrop item;
        while((item=TuinGearDrop(it.Next())))
        {
            double distance=Owner.Distance3D(item);
            if(distance>closest || level.time<item.ReadyAt || !Owner.CheckSight(item))continue;
            if(abs(Actor.deltaangle(Owner.Angle,Owner.AngleTo(item,true)))>40)continue;
            closest=distance;Focus=item;
        }
        if(blocked || !Focus || Focus!=HoldTarget){Hold=0;HoldTarget=Focus;}
        if(!down || blocked || !Focus || Consumed)return;
        if(++Hold>=105){Consumed=true;Hold=0;Equip(Focus);}
    }
    override void Tick()
    {
        Super.Tick();if(!Owner || !Owner.player)return;
        if(ClockMap!=level.MapName)
        {
            ClockMap=level.MapName;LastHurt=level.time;PhantomUntil=BastionUntil=0;
            ShieldReady=Kind[0]==19?level.time+Interval(20,Rarity[0])*35:0;BastionReady=0;
            DuelTarget=null;DuelStacks=0;Hold=0;HoldTarget=null;Focus=null;Consumed=false;
            AmmoItems.Clear();AmmoAmounts.Clear();LastNearAmmo=false;
        }
        let armor=BasicArmor(Owner.FindInventory('BasicArmor'));
        if(Kind[0]>0)
        {
            int remaining=armor?armor.Amount:0;
            if(remaining<=0 && Durability[0]>0 && Kind[0]==20 && level.time>=BastionReady)
            {BastionUntil=level.time+Value(140,Rarity[0]);BastionReady=level.time+Interval(60,Rarity[0])*35;BastionReduction=.25*Power(Rarity[0]);Owner.A_Log("LAST BASTION");
                TuinBonusFeedback.Show(Owner,"gear_bastion","LAST BASTION",int(BastionReduction*100+.5),"% RESIST",BastionUntil-level.time,true);}
            if(armor && remaining>0 && armor.ArmorType!='TuinGearArmor')Kind[0]=0;
            Durability[0]=remaining;
            if(remaining<=0)Kind[0]=0;
        }
        double speed=Owner.Health>0?1.:0.;
        if(Owner.Health>0)
        {
            if(Kind[1]>0 && Durability[1]>0)speed+=clamp(Rarity[1],0,4)*.03;
            if(Active(1,1))speed+=Value(10,Rarity[1])*.01;
            if(Active(3,5))speed+=Value(5,Rarity[3])*.01;
            if(Active(0,11) && level.time<PhantomUntil)speed+=Value(15,Rarity[0])*.01;
            if(Active(1,5) && level.time<LastHurt+Value(70,Rarity[1]))speed+=Value(20,Rarity[1])*.01;
        }
        if(AppliedSpeed==0)AppliedSpeed=1;
        if(speed>0){Owner.Speed=Owner.Speed/AppliedSpeed*speed;AppliedSpeed=speed;}
        bool noThrust=Active(0,12);
        if(AppliedMass==0)AppliedMass=1;
        double massFactor=Active(1,2)?1.+Power(Rarity[1]):1.;
        Owner.Mass=int(Owner.Mass/AppliedMass*massFactor+.5);AppliedMass=massFactor;
        if(noThrust && !ThrustChanged){SavedThrust=Owner.bDONTTHRUST;Owner.bDONTTHRUST=true;ThrustChanged=true;}
        else if(!noThrust && ThrustChanged){Owner.bDONTTHRUST=SavedThrust;ThrustChanged=false;}
        if(Owner.Health<=0)return;
        if(++HealClock%35==0)
        {
            int health=Owner.Health,points=TuinBonusFeedback.Armor(Owner);
            if(Active(0,2) && HealClock%(Interval(5,Rarity[0])*35)==0 && Owner.Health<Owner.GetMaxHealth(true))Owner.GiveBody(1,Owner.GetMaxHealth(true));
            if(Active(1,3) && HealClock%(Interval(10,Rarity[1])*35)==0 && Owner.Health<Owner.GetMaxHealth(true))Owner.GiveBody(1,Owner.GetMaxHealth(true));
            if(Active(3,3) && HealClock%(Interval(10,Rarity[3])*35)==0 && Owner.Health<Owner.GetMaxHealth(true))Owner.GiveBody(1,Owner.GetMaxHealth(true));
            if(Active(0,16) && level.time-LastHurt>=Interval(8,Rarity[0])*35 && armor.Amount<Value(50,Rarity[0]))
            {armor.Amount=min(Value(50,Rarity[0]),armor.Amount+Value(1,Rarity[0]));Durability[0]=armor.Amount;}
            TuinBonusFeedback.Gains(Owner,"gear_regen","REGENERATION",health,points);
        }
        CheckAmmoPickups();
    }
    Default { Inventory.MaxAmount 1; +INVENTORY.UNDROPPABLE +INVENTORY.UNCLEARABLE +INVENTORY.KEEPDEPLETED }

    ui static void DrawPickup(Actor pawn,double frac)
    {
        let gear=Get(pawn);if(!gear || !gear.Focus)return;
        let drop=gear.Focus;
        double w=Screen.GetWidth(),h=Screen.GetHeight(),s=min(w/1100.,h/750.);
        double x=w*.53,y=min(h*.43,h-308*s);
        Font f=Font.GetFont('TinyBaby');
        Screen.Dim(Color(3,10,20),.96,int(x-12*s),int(y-12*s),int(w*.43),int(306*s));
        Screen.Dim(Tint(drop.Slot,drop.Kind),1,int(x-12*s),int(y-12*s),int(3*s),int(306*s));
        TuinWeaponTraits.FluidText(f,Ink(drop.Rarity),x,y,FullName(drop.Slot,drop.Kind,drop.Rarity),1.8*s,w*.40,drop.Rarity==4,drop.Rarity>0,false,Quality(drop.Rarity));
        String identity=TierName(drop.Rarity).." / "..ItemName(drop.Slot,drop.Kind);
        Screen.DrawText(f,Ink(drop.Rarity),x,y+20*s,identity,DTA_ScaleX,1.1*s,DTA_ScaleY,1.1*s);
        String effect=Effect(drop.Slot,drop.Kind,drop.Rarity);
        double ts=min(1.2*s,w*.40/max(1,f.StringWidth(effect)));
        Screen.DrawText(f,Font.CR_WHITE,x,y+39*s,effect,DTA_ScaleX,ts,DTA_ScaleY,ts);
        Screen.DrawText(f,Ink(drop.Rarity),x,y+56*s,Signature(drop.Slot,drop.Rarity),DTA_ScaleX,1.1*s,DTA_ScaleY,1.1*s);
        Screen.DrawText(f,Font.CR_GOLD,x,y+74*s,String.Format("%d / %d %s",drop.Durability,drop.Maximum,drop.Slot==0?"ARMOR":"DURABILITY"),DTA_ScaleX,1.3*s,DTA_ScaleY,1.3*s);
        int slot=drop.Slot,kind=gear.Kind[slot],tier=gear.Rarity[slot];
        int remaining=gear.Durability[slot],cap=gear.Maximum[slot];
        double protection=0;
        if(slot==0)
        {
            let armor=BasicArmor(pawn.FindInventory('BasicArmor'));
            remaining=armor?armor.Amount:0;protection=armor?armor.SavePercent:0;
            if(!kind && remaining>0){kind=21;tier=0;cap=max(remaining,armor.ActualSaveAmount);}
            Screen.DrawText(f,Font.CR_LIGHTBLUE,x,y+93*s,String.Format("ABSORBS %d%% OF INCOMING DAMAGE",int(drop.Protection*100+.5)),DTA_ScaleX,1.15*s,DTA_ScaleY,1.15*s);
        }
        Screen.Dim(Color(40,70,95),1,int(x),int(y+113*s),int(w*.39),int(s));
        Screen.DrawText(f,Font.CR_GRAY,x,y+124*s,"CURRENTLY EQUIPPED",DTA_ScaleX,1.05*s,DTA_ScaleY,1.05*s);
        String current=kind>0?FullName(slot,kind,tier):"EMPTY SLOT";
        double cs=min(1.5*s,w*.39/max(1,f.StringWidth(current)));
        Screen.DrawText(f,Ink(tier),x,y+140*s,current,DTA_ScaleX,cs,DTA_ScaleY,cs);
        String currentStats=String.Format("%d / %d %s",remaining,cap,slot==0?"ARMOR":"DURABILITY");
        if(slot==0 && remaining>0)currentStats.AppendFormat(" / ABSORBS %d%%",int(protection*100+.5));
        if(kind>0 && remaining<=0)currentStats="BROKEN / EFFECT INACTIVE";
        Screen.DrawText(f,Font.CR_GOLD,x,y+162*s,currentStats,DTA_ScaleX,1.2*s,DTA_ScaleY,1.2*s);
        String oldEffect=kind>0?Effect(slot,kind,tier):"NO EQUIPMENT BONUS";
        double os=min(1.15*s,w*.39/max(1,f.StringWidth(oldEffect)));
        Screen.DrawText(f,Font.CR_WHITE,x,y+182*s,oldEffect,DTA_ScaleX,os,DTA_ScaleY,os);
        if(kind>0 && kind!=21)Screen.DrawText(f,Ink(tier),x,y+200*s,Signature(slot,tier),DTA_ScaleX,1.05*s,DTA_ScaleY,1.05*s);
        int delta=drop.Durability-remaining;
        String change=String.Format("SWAP: %+d %s",delta,slot==0?"ARMOR POINTS":"DURABILITY");
        if(slot==0)change.AppendFormat(" / %+d%% ABSORPTION",int(drop.Protection*100+.5)-int(protection*100+.5));
        Screen.DrawText(f,delta>0?Font.CR_GREEN:delta<0?Font.CR_ORANGE:Font.CR_WHITE,x,y+224*s,change,DTA_ScaleX,1.15*s,DTA_ScaleY,1.15*s);
        Screen.DrawText(f,Font.CR_GRAY,x,y+244*s,"REPLACES THIS SLOT / OLD GEAR DROPS SAFELY",DTA_ScaleX,1.0*s,DTA_ScaleY,1.0*s);
        Screen.DrawText(f,Font.CR_CYAN,x,y+264*s,"HOLD USE [E] 3 SECONDS TO EQUIP / SWAP",DTA_ScaleX,1.15*s,DTA_ScaleY,1.15*s);
        Screen.Dim(Color(25,45,65),1,int(x),int(y+283*s),int(w*.39),int(4*s));
        Screen.Dim(Tint(drop.Slot,drop.Kind),1,int(x),int(y+283*s),int(w*.39*clamp((gear.Hold+frac)/105.,0.,1.)),int(4*s));
    }
}

class TuinGearSlow : Inventory
{
    double OriginalSpeed;
    int TimeLeft;
    override void BeginPlay(){Super.BeginPlay();TimeLeft=70;}
    override void Tick()
    {
        Super.Tick();if(!Owner)return;
        if(OriginalSpeed==0){OriginalSpeed=Owner.Speed;Owner.Speed*=.65;}
        if(--TimeLeft<=0 || Owner.Health<=0){Owner.Speed=OriginalSpeed;Destroy();}
    }
    Default { Inventory.MaxAmount 1; +INVENTORY.UNDROPPABLE }
}

class TuinGearDrop : Actor
{
    int Slot,Kind,Durability,Maximum,ReadyAt,Rarity;
    double Protection;
    override void BeginPlay()
    {
        Super.BeginPlay();Slot=Random[TuinGear](0,3);
        Kind=Slot==0?TuinEquipment.RollArmor():Random[TuinGear](1,6);
        Rarity=TuinEquipment.RollRarity();
        Maximum=TuinEquipment.TierMaximum(Slot==0?(self is 'TuinGearBlueDrop'?250:150):300,Rarity);
        Durability=Maximum;Protection=self is 'TuinGearBlueDrop'?.5:.33335;
        Configure();
    }
    void Configure()
    {
        if(Slot==0)SetState(FindState('Armor'),true);
        else if(Slot==1)SetState(FindState('Boots'),true);
        else if(Slot==2)SetState(FindState('Gloves'),true);
        else SetState(FindState('Helmets'),true);
        if(Slot>0)Frame=clamp(Kind-1,0,5);
        Tics=-1;
        if(Slot==0)A_SetTranslation(Name(String.Format("TuinArmor%d",clamp(Kind,1,20))));
        else Translation=0;
        Rarity=clamp(Rarity,0,4);
        SetTag(TuinEquipment.TierName(Rarity).." "..TuinEquipment.FullName(Slot,Kind,Rarity));
        Color glow=Rarity>0?TuinWeaponDrop.QualityColor(TuinEquipment.Quality(Rarity)):TuinEquipment.Tint(Slot,Kind);
        A_AttachLight('TuinGearGlow',DynamicLight.PulseLight,glow,24+Rarity*5,40+Rarity*12,DynamicLight.LF_ATTENUATE,(0,0,12),1.);
    }
    override void Tick()
    {
        Super.Tick();
        if(Rarity<=0 || level.time%(18-Rarity*3)!=0)return;
        Color col=TuinWeaponDrop.QualityColor(TuinEquipment.Quality(Rarity));
        for(int i=0;i<Rarity;i++)
        {
            double angle=level.time*3+i*360./Rarity;
            A_SpawnParticle(col,SPF_FULLBRIGHT|SPF_FACECAMERA,14+Rarity*3,1.+Rarity*.25,angle,
                cos(angle)*(13+Rarity),sin(angle)*(13+Rarity),4+Random[TuinGearFX](0,24),
                0,0,.25,0,0,.01,.8,-.01);
        }
    }
    Default { Radius 16; Height 20; -SOLID +NOBLOOD +FORCEXYBILLBOARD }
    States
    {
    Spawn:
    Armor: ARM1 A -1; Stop;
    Boots: TGBO A -1; Stop;
    Gloves: TGGL A -1; Stop;
    Helmets: TGHE A -1; Stop;
    }
}
class TuinGearBlueDrop : TuinGearDrop {}

class TuinEquipmentMenu : OptionMenu
{
    override void Init(Menu parent,OptionMenuDescriptor desc){Super.Init(parent,desc);DontDim=true;DontBlur=true;}
    override void Drawer()
    {
        double w=Screen.GetWidth(),h=Screen.GetHeight(),s=min(w/1100.,h/850.);
        Screen.Dim(Color(3,10,20),.97,int(w*.16),int(h*.12),int(w*.68),int(h*.76));
        TuinRunArt.Title("YOUR EQUIPMENT",Font.CR_LIGHTBLUE,w*.20,h*.17,2*s,-3,1,MSTimeF()/1000.);
        Actor pawn=players[consoleplayer].mo;let gear=TuinEquipment.Get(pawn);
        Font f=Font.GetFont('TinyBaby');
        for(int slot=0;slot<4;slot++)
        {
            int kind=gear?gear.Kind[slot]:0;
            int tier=gear?clamp(gear.Rarity[slot],0,4):0;
            int durability=gear?gear.Durability[slot]:0;
            String category=slot==0?"ARMOR":slot==1?"BOOTS":slot==2?"GLOVES":"HELMET";
            double y=h*(.26+slot*.14);
            Screen.Dim(Color(8,25,45),1,int(w*.20),int(y),int(w*.60),int(h*.13));
            Screen.Dim(TuinEquipment.Tint(slot,max(1,kind)),1,int(w*.20),int(y),int(4*s),int(h*.13));
            String title=category.." / "..TuinEquipment.FullName(slot,kind,tier);
            if(kind==0 && slot==0 && pawn)
            {
                let armor=BasicArmor(pawn.FindInventory('BasicArmor'));
                if(armor && armor.Amount>0){title="ARMOR / STANDARD ARMOR";durability=armor.Amount;}
            }
            TuinWeaponTraits.FluidText(f,TuinEquipment.Ink(tier),w*.22,y+10*s,title,1.8*s,w*.48,tier==4,tier>0,false,TuinEquipment.Quality(tier));
            if(kind>0)Screen.DrawText(f,TuinEquipment.Ink(tier),w*.22,y+30*s,TuinEquipment.TierName(tier).." / "..TuinEquipment.ItemName(slot,kind),DTA_ScaleX,1.05*s,DTA_ScaleY,1.05*s);
            String status=String.Format("%s %d",slot==0?"PROTECTION POINTS":"DURABILITY",durability);
            if(slot==0 && pawn)
            {
                let armor=BasicArmor(pawn.FindInventory('BasicArmor'));
                if(armor && armor.Amount>0)status.AppendFormat(" / ABSORBS %d%%",int(armor.SavePercent*100+.5));
            }
            if(kind>0 && durability<=0)status="BROKEN / EFFECT INACTIVE";
            if(gear && slot==0 && kind==19)status.AppendFormat(" / SHIELD %s",level.time>=gear.ShieldReady?"READY":String.Format("%dS",(gear.ShieldReady-level.time+34)/35));
            Screen.DrawText(f,Font.CR_GOLD,w*.22,y+48*s,status,DTA_ScaleX,1.25*s,DTA_ScaleY,1.25*s);
            String effect=TuinEquipment.Effect(slot,kind,tier);
            double textScale=min(1.2*s,w*.43/max(1,f.StringWidth(effect)));
            Screen.DrawText(f,Font.CR_WHITE,w*.22,y+68*s,effect,DTA_ScaleX,textScale,DTA_ScaleY,textScale);
            if(kind>0)Screen.DrawText(f,TuinEquipment.Ink(tier),w*.22,y+84*s,TuinEquipment.Signature(slot,tier),DTA_ScaleX,1.05*s,DTA_ScaleY,1.05*s);
            if(durability>0)
            {
                String icon=slot==0?"ARM1A0":String.Format("graphics/Equipment/%s%d.png",slot==1?"Boots":slot==2?"Gloves":"Helmets",clamp(kind,1,6));
                TextureID picture=TexMan.CheckForTexture(icon,TexMan.Type_Any);
                if(picture.IsValid())Screen.DrawTexture(picture,false,w*.73,y+7*s,DTA_DestWidthF,64*s,DTA_DestHeightF,64*s,
                    DTA_LeftOffset,0,DTA_TopOffset,0,
                    DTA_TranslationIndex,slot==0?Translation.GetID(Name(String.Format("TuinArmor%d",clamp(kind,1,20)))):0);
                double cap=gear?max(1,gear.Maximum[slot]):max(1,durability);
                Screen.Dim(Color(25,45,65),1,int(w*.22),int(y+101*s),int(w*.42),int(4*s));
                Screen.Dim(TuinEquipment.Tint(slot,max(1,kind)),1,int(w*.22),int(y+101*s),int(w*.42*clamp(durability/cap,0.,1.)),int(4*s));
            }
        }
        Screen.DrawText(f,Font.CR_GRAY,w*.20,h*.83,"HOLD USE 3S: SWAP NEARBY GEAR / ESC: BACK",DTA_ScaleX,1.4*s,DTA_ScaleY,1.4*s);
    }
}
