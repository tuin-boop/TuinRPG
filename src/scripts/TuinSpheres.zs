// Temporary powers replacing world invisibility spheres. One power at a time.
class TuinSpherePower : Inventory
{
    int Kind,Remaining,Clock,CoinRemainder,RushTics,RageTics,Hold;
    double AppliedSpeed;
    bool Consumed;
    TuinSphereDrop Focus,HoldTarget;
    clearscope static TuinSpherePower Get(Actor pawn)
    {return pawn?TuinSpherePower(pawn.FindInventory('TuinSpherePower')):null;}
    static TuinSpherePower Ensure(Actor pawn)
    {
        if(!pawn)return null;
        let power=Get(pawn);
        return power?power:TuinSpherePower(pawn.GiveInventoryType('TuinSpherePower'));
    }
    clearscope static String PowerName(int kind)
    {
        String names[36]={"SHADOW VEIL","WRATH","HASTE","IRON SKIN","RENEWAL","ARMOR MENDER","SIPHON","GOLD RUSH","FIRST BLOOD","EXECUTIONER","FRENZY","FIRE WARD","TOXIN WARD","BLAST WARD","STORM WARD","THORN AURA","DEAD EYE","BLOOD RUSH","AMMO WELL","PHOENIX",
            "TITAN FIST","HELLFIRE","SKULL CRUSHER","BLOOD REAVER","ARMOR RENDER","STEEL FIST","ADRENALINE","PREDATOR","BONE WARD","BLOOD HARVEST","CRUSHING BLOWS","OVERDOSE","WARCRY","INFERNAL HEART","BLOODTHORNS","LAST LAUGH"};
        return names[clamp(kind-1,0,35)];
    }
    clearscope static String Description(int kind)
    {
        String text[36]={"Partial invisibility: enemies aim less accurately.","+20% weapon damage.","+20% movement speed.","Take 15% less damage.","Regenerate 1 health every 2 seconds.","Restore 1 armor per second, up to 100 armor.","Kills restore 3 health, up to normal maximum.","Coin pickups give 25% extra coins.","+25% damage against full-health monsters.","+25% damage below 25% enemy health.","+25% damage while below 30% health.","Take 50% less fire damage.","Take 50% less poison damage.","Take 40% less explosive damage.","Take 40% less energy damage.","Reflect 20% of nearby melee damage.","+10 percentage points of critical chance, within cap.","Kills grant +25% movement speed for 4 seconds.","Restore a little held-weapon ammo every 5 seconds.","Survive one fatal hit at 1 health; consumes the power.",
            "Fists and chainsaw deal triple damage.","+35% damage from fire attacks.","+40% damage against Legendary+ monsters and bosses.","Heal for 10% of damage dealt, up to normal maximum.","+30% damage against Armored monsters.","+25% melee damage; take 20% less damage.","Guns fire 35% faster, within the normal speed cap.","+30% damage against monsters below half health.","Take 25% less damage.","Kills heal 5 HP and restore 2 armor, armor cap 100.","+20 percentage points of critical chance, within cap.","Regenerate 2 health per second, up to normal maximum.","After losing health: +30% damage for 5 seconds.","Below 30% health: +35% damage and 20% less damage taken.","Reflect 40% of nearby melee damage.","Kills grant +30% damage for 5 seconds."};
        return text[clamp(kind-1,0,35)];
    }
    clearscope static String AttackScope(int kind)
    {
        if(kind==21 || kind==26)return "FISTS & CHAINSAW";
        if(kind==22)return "FIRE ATTACKS";
        if(kind==27)return "GUNS";
        if(kind==2 || kind==9 || kind==10 || kind==11 || kind==17 || kind==23 ||
            kind==24 || kind==25 || kind==28 || kind==31 || kind==33 || kind==34 || kind==36)return "ALL WEAPONS";
        return "PLAYER EFFECT";
    }
    clearscope bool Active(int type){return Kind==type && Remaining>0;}
    void EndPower()
    {
        TuinBonusFeedback.ClearPower(Owner);
        if(Owner)
        {
            if(AppliedSpeed>0)Owner.Speed/=AppliedSpeed;
            Owner.TakeInventory('TuinSphereVeil',0x7fffffff);
        }
        AppliedSpeed=0;Kind=Remaining=RushTics=RageTics=0;
    }
    void ActivatePower(int type)
    {
        if(!Owner || !Owner.player)return;
        EndPower();Kind=clamp(type,1,36);Remaining=60*35;Clock=CoinRemainder=0;
        if(Kind>20)
        {
            // Replace old stock/Fluid berserk powers rather than multiplying them.
            class<Inventory> oldRage=(class<Inventory>)(FindClass('MRIntWeaps_RagePower','Inventory'));
            if(oldRage)Owner.TakeInventory(oldRage,0x7fffffff);
            Owner.TakeInventory('PowerStrength',0x7fffffff);
        }
        if(Kind>20 && Owner.Health<100)Owner.GiveBody(100,100);
        if(Kind==1)Owner.GiveInventoryType('TuinSphereVeil');
        // Always-on combat bonuses are visible for their actual power lifetime.
        // Conditional bonuses announce only when their condition is met.
        if(Kind==2 || Kind==21 || Kind==22 || Kind==26)
            TuinBonusFeedback.Show(Owner,"power_damage",PowerName(Kind),Kind==2?20:Kind==21?200:Kind==22?35:25,"% DMG",Remaining,true,false,AttackScope(Kind));
        if(Kind==3)TuinBonusFeedback.Show(Owner,"power_speed",PowerName(Kind),20,"% SPEED",Remaining,true);
        if(Kind==4 || Kind==26 || Kind==29)
            TuinBonusFeedback.Show(Owner,"power_defense",PowerName(Kind),Kind==4?15:Kind==26?20:25,"% RESIST",Remaining,true);
        if(Kind==17 || Kind==31)
            TuinBonusFeedback.Show(Owner,"power_crit",PowerName(Kind),Kind==17?10:20,"% CRIT",Remaining,true,false,"ALL WEAPONS / WITHIN CAP");
        if(Kind==27)TuinBonusFeedback.Show(Owner,"power_rate",PowerName(Kind),35,"% FIRE RATE",Remaining,true,false,"GUNS / WITHIN CAP");
        let h=TuinRPGHandler(EventHandler.Find('TuinRPGHandler'));
        if(h)h.SetLootNotification(Owner.PlayerNumber(),PowerName(Kind).." / 60 SECONDS",2);
        Owner.A_StartSound("misc/p_pkup",CHAN_ITEM);
        Owner.A_Log(PowerName(Kind)..": "..Description(Kind).." (60 seconds)");
    }
    static int Attack(Actor pawn,Actor target,int damage,Name type='None',Actor inflictor=null)
    {
        let g=Get(pawn);if(!g || g.Remaining<=0 || !target)return damage;
        let h=TuinRPGHandler(EventHandler.Find('TuinRPGHandler'));
        if(h && h.ApplyingBonusDamage)return damage;
        let md=TuinRPGHandler.GetMonsterData(target);
        bool boost=g.Active(2) || (g.Active(9) && md && target.Health>=md.ScaledMaxHealth) ||
            (g.Active(10) && md && target.Health*4<=md.ScaledMaxHealth) ||
            (g.Active(11) && pawn.Health*100<pawn.GetMaxHealth(true)*30);
        double factor=boost?(g.Kind==2?1.20:1.25):1.;
        int family=pawn.player?TuinRPGHandler.WeaponFamily(pawn.player.ReadyWeapon):0;
        bool melee=family==2 && (!inflictor || !inflictor.bMISSILE) && pawn.Distance3D(target)<128;
        if(g.Active(21) && melee)factor=3.;
        String label=String.Format("%s %s",type,inflictor?inflictor.GetClassName():'None').MakeLower();
        if(g.Active(22) && (type=='Fire' || label.IndexOf("burn")>=0 || label.IndexOf("flame")>=0))factor=1.35;
        if(g.Active(23) && md && (md.MonsterRarity>=4 || target.bBOSS))factor=1.4;
        if(g.Active(25) && md && (md.AffixFlags & TuinMonsterData.AFFIX_ARMORED))factor=1.3;
        if(g.Active(26) && melee)factor=1.25;
        if(g.Active(28) && md && target.Health*2<md.ScaledMaxHealth)factor=1.3;
        if(g.Active(33) && g.RageTics>0)factor=1.3;
        if(g.Active(34) && pawn.Health*100<pawn.GetMaxHealth(true)*30)factor=1.35;
        if(g.Active(36) && g.RushTics>0)factor=1.3;
        if(factor>1.)TuinBonusFeedback.Show(pawn,"power_damage",PowerName(g.Kind),int((factor-1)*100+.5),"% DMG",
            min(g.Remaining,g.Active(36)?g.RushTics:g.Active(33)?g.RageTics:
                g.Active(2) || g.Active(21) || g.Active(22) || g.Active(26)?g.Remaining:70),false,false,AttackScope(g.Kind));
        return factor==1.?damage:max(1,int(damage*factor+.5));
    }
    static int Defend(Actor pawn,int damage,Name type,int flags,Actor inflictor,Actor source)
    {
        let g=Get(pawn);
        if(!g || g.Remaining<=0 || damage<=0 || (flags & DMG_FORCED) || type=='Telefrag' || type=='Exit')return damage;
        String label=String.Format("%s %s",type,inflictor?inflictor.GetClassName():'None').MakeLower();
        double factor=1;
        if(g.Active(4))factor=.85;
        if(g.Active(26))factor=.8;
        if(g.Active(29))factor=.75;
        if(g.Active(34) && pawn.Health*100<pawn.GetMaxHealth(true)*30)factor=.8;
        if(g.Active(12) && (type=='Fire' || label.IndexOf("burn")>=0 || label.IndexOf("flame")>=0))factor=.5;
        if(g.Active(13) && label.IndexOf("poison")>=0)factor=.5;
        if(g.Active(14) && (label.IndexOf("rocket")>=0 || label.IndexOf("explos")>=0 || label.IndexOf("grenade")>=0))factor=.6;
        if(g.Active(15) && (type=='Electric' || label.IndexOf("plasma")>=0 || label.IndexOf("bfg")>=0 || label.IndexOf("laser")>=0))factor=.6;
        if((g.Active(16) || g.Active(35)) && source && source!=pawn && source.Distance3D(pawn)<96 &&
            (!inflictor || inflictor==source) && type!='TuinSphereThorns' && type!='TuinThorns')
        {
            let h=TuinRPGHandler(EventHandler.Find('TuinRPGHandler'));
            bool previous=h?h.ApplyingBonusDamage:false;
            if(h)h.ApplyingBonusDamage=true;
            source.DamageMobj(pawn,pawn,max(1,int(damage*(g.Kind==35?.4:.2)+.5)),'TuinSphereThorns',DMG_FORCED);
            TuinBonusFeedback.Show(pawn,"power_reflect",PowerName(g.Kind),g.Kind==35?40:20,"% REFLECT");
            if(h)h.ApplyingBonusDamage=previous;
        }
        damage=max(1,int(damage*factor+.5));
        if(g.Active(20) && pawn.Health>0)
        {
            let armor=BasicArmor(pawn.FindInventory('BasicArmor'));
            int absorbed=armor?min(armor.Amount,int(damage*armor.SavePercent)):0;
            if(damage-absorbed>=pawn.Health)
            {
                if(armor)armor.Amount=0;
                g.EndPower();pawn.A_Log("PHOENIX / FATAL HIT SURVIVED");
                TuinBonusFeedback.Show(pawn,"saved", "PHOENIX",1,"HP SAVED",105,true);
                return max(0,pawn.Health-1);
            }
        }
        if(factor<1.)TuinBonusFeedback.Show(pawn,"power_defense",PowerName(g.Kind),int((1-factor)*100+.5),"% RESIST",
            g.Active(4) || g.Active(26) || g.Active(29)?g.Remaining:70);
        return damage;
    }
    static int Coins(Actor pawn,int amount)
    {
        let g=Get(pawn);if(!g || !g.Active(8))return amount;
        int extra=amount*25+g.CoinRemainder;g.CoinRemainder=extra%100;
        TuinBonusFeedback.Show(pawn,"power_coins",PowerName(g.Kind),extra/100,"COINS",70,true,true);
        return amount+extra/100;
    }
    static void Kill(Actor pawn)
    {
        let g=Get(pawn);if(!g || pawn.Health<=0)return;
        int health=pawn.Health,armor=TuinBonusFeedback.Armor(pawn);
        if(g.Active(7))pawn.GiveBody(3,pawn.GetMaxHealth(true));
        if(g.Active(18))
        {g.RushTics=4*35;TuinBonusFeedback.Show(pawn,"power_speed",PowerName(g.Kind),25,"% SPEED",min(g.Remaining,g.RushTics),true);}
        if(g.Active(30)){pawn.GiveBody(5,pawn.GetMaxHealth(true));pawn.GiveInventory('TuinSphereArmorPoint',2);}
        if(g.Active(36))
        {g.RushTics=5*35;TuinBonusFeedback.Show(pawn,"power_damage",PowerName(g.Kind),30,"% DMG",min(g.Remaining,g.RushTics),true,false,AttackScope(g.Kind));}
        TuinBonusFeedback.Gains(pawn,"power_kill",PowerName(g.Kind),health,armor);
    }
    void PollUse(bool down,bool blocked)
    {
        if(!down){Hold=0;HoldTarget=null;Consumed=false;}
        Focus=null;
        if(blocked){Hold=0;HoldTarget=null;return;}
        double closest=128;let it=ThinkerIterator.Create('TuinSphereDrop');TuinSphereDrop item;
        while((item=TuinSphereDrop(it.Next())))
        {
            double distance=Owner.Distance3D(item);
            if(distance>closest || !Owner.CheckSight(item) || abs(Actor.deltaangle(Owner.Angle,Owner.AngleTo(item,true)))>40)continue;
            closest=distance;Focus=item;
        }
        if(!Focus || Focus!=HoldTarget){Hold=0;HoldTarget=Focus;}
        if(!down || !Focus || Consumed)return;
        if(++Hold>=105)
        {
            Consumed=true;Hold=0;ActivatePower(Focus.Kind);Focus.PickupBurst();
            if(Focus.bCOUNTITEM){level.found_items++;Owner.player.itemcount++;Focus.bCOUNTITEM=false;}
            Focus.Destroy();Focus=HoldTarget=null;
        }
    }
    override void Tick()
    {
        Super.Tick();if(!Owner || !Owner.player)return;
        if(Remaining<=0)return;
        if(Owner.Health<=0){EndPower();return;}
        if(--Remaining<=0){Owner.A_Log(PowerName(Kind).." / EXPIRED");EndPower();return;}
        Clock++;
        int health=Owner.Health,armor=TuinBonusFeedback.Armor(Owner);
        if((Active(11) || Active(34)) && Owner.Health*100<Owner.GetMaxHealth(true)*30)
            TuinBonusFeedback.Show(Owner,"power_damage",PowerName(Kind),Kind==34?35:25,"% DMG",min(Remaining,2),false,false,AttackScope(Kind));
        double speed=Active(3)?1.20:Active(18) && RushTics>0?1.25:1.;
        Owner.Speed=Owner.Speed/(AppliedSpeed>0?AppliedSpeed:1.)*speed;AppliedSpeed=speed;
        if(RushTics>0)RushTics--;
        if(RageTics>0)RageTics--;
        if(Active(5) && Clock%70==0)Owner.GiveBody(1,Owner.GetMaxHealth(true));
        if(Active(6) && Clock%35==0)Owner.GiveInventory('TuinSphereArmorPoint',1);
        if(Active(32) && Clock%35==0)Owner.GiveBody(2,Owner.GetMaxHealth(true));
        if(Active(19) && Clock%175==0 && Owner.player.ReadyWeapon)
        {
            let weapon=Owner.player.ReadyWeapon;
            let ammo=weapon.AmmoType1?Ammo(Owner.FindInventory(weapon.AmmoType1)):null;
            int amount=ammo is 'Clip'?10:ammo is 'Shell'?2:ammo is 'Cell'?10:ammo is 'ID24Fuel'?5:1;
            if(ammo)
            {int before=ammo.Amount;ammo.Amount=min(ammo.MaxAmount,ammo.Amount+amount);
                TuinBonusFeedback.Show(Owner,"power_ammo",PowerName(Kind),ammo.Amount-before,"AMMO",70,true,true);}
        }
        TuinBonusFeedback.Gains(Owner,"power_regen",PowerName(Kind),health,armor);
    }
    ui static void Draw(Actor pawn,double frac)
    {
        let g=Get(pawn);if(!g)return;
        double w=Screen.GetWidth(),h=Screen.GetHeight(),s=min(w/1100.,h/750.);
        Font f=Font.GetFont('TinyBaby');
        if(g.Remaining>0)
        {
            String active=String.Format("%s / %dS",PowerName(g.Kind),(g.Remaining+34)/35);
            Screen.DrawText(f,Font.CR_CYAN,w*.56,h*.86,active,DTA_ScaleX,1.3*s,DTA_ScaleY,1.3*s);
            Screen.DrawText(f,Font.CR_WHITE,w*.56,h*.86+14*s,AttackScope(g.Kind),DTA_ScaleX,1.05*s,DTA_ScaleY,1.05*s);
        }
        if(!g.Focus)return;
        double x=w*.53,y=h*.58;
        Screen.Dim(Color(3,10,20),.96,int(x-12*s),int(y-12*s),int(w*.43),int(154*s));
        TuinWeaponTraits.FluidText(f,g.Focus.Kind>20?Font.CR_ORANGE:Font.CR_CYAN,x,y,PowerName(g.Focus.Kind)..(g.Focus.Kind>20?" BERSERK":" SPHERE"),1.8*s,w*.39,false,true,false,2);
        String text=Description(g.Focus.Kind);double ts=min(1.2*s,w*.39/max(1,f.StringWidth(text)));
        Screen.DrawText(f,Font.CR_WHITE,x,y+28*s,text,DTA_ScaleX,ts,DTA_ScaleY,ts);
        Screen.DrawText(f,Font.CR_GOLD,x,y+50*s,"60 SECONDS / "..AttackScope(g.Focus.Kind),DTA_ScaleX,1.05*s,DTA_ScaleY,1.05*s);
        String old=g.Remaining>0?String.Format("REPLACES %s / %dS LEFT",PowerName(g.Kind),(g.Remaining+34)/35):"NO SPHERE POWER ACTIVE";
        Screen.DrawText(f,Font.CR_GRAY,x,y+72*s,old,DTA_ScaleX,1.05*s,DTA_ScaleY,1.05*s);
        Screen.DrawText(f,Font.CR_CYAN,x,y+100*s,"HOLD USE [E] 3 SECONDS TO ACTIVATE",DTA_ScaleX,1.2*s,DTA_ScaleY,1.2*s);
        Screen.Dim(Color(25,45,65),1,int(x),int(y+126*s),int(w*.39),int(4*s));
        Screen.Dim(Color(0,220,220),1,int(x),int(y+126*s),int(w*.39*clamp((g.Hold+frac)/105.,0.,1.)),int(4*s));
    }
    Default { Inventory.MaxAmount 1; +INVENTORY.UNDROPPABLE +INVENTORY.UNCLEARABLE +INVENTORY.KEEPDEPLETED }
}

class TuinSphereDrop : Actor
{
    int Kind,Age;
    clearscope static Color GlowColor(int kind)
    {
        if(kind>20)
        {
            Color rage[16]={Color(235,80,60),Color(255,85,5),Color(175,160,130),Color(255,20,20),Color(230,150,90),Color(200,40,40),Color(255,95,35),Color(240,55,20),Color(210,205,190),Color(255,40,5),Color(150,160,165),Color(255,30,70),Color(230,65,20),Color(255,70,10),Color(210,35,35),Color(220,225,230)};
            return rage[clamp(kind-21,0,15)];
        }
        Color colors[20]={Color(160,60,255),Color(255,60,12),Color(30,225,255),Color(255,190,40),Color(70,255,60),Color(80,240,255),Color(255,35,100),Color(255,200,30),Color(245,30,65),Color(190,40,255),Color(255,95,10),Color(255,135,30),Color(80,255,30),Color(255,160,50),Color(25,210,255),Color(80,230,30),Color(235,50,220),Color(255,30,90),Color(30,235,255),Color(255,210,45)};
        return colors[clamp(kind-1,0,19)];
    }
    virtual void Configure()
    {
        Frame=clamp(Kind-1,0,19);Tics=-1;
        SetTag(TuinSpherePower.PowerName(Kind)..(Kind>20?" BERSERK":" SPHERE"));
        A_AttachLight('TuinSphereGlow',DynamicLight.PulseLight,GlowColor(Kind),28,48,DynamicLight.LF_ATTENUATE,(0,0,24),1.);
    }
    override void BeginPlay()
    {
        Super.BeginPlay();Kind=Random[TuinSphere](1,20);
        Configure();
    }
    override void Tick()
    {
        Super.Tick();Age++;
        bool watching=false;
        for(int p=0;p<8;p++)if(playerInGame[p] && players[p].mo && players[p].mo.Health>0)
        {
            Actor pawn=players[p].mo;
            if(pawn.Distance3D(self)<192 && abs(Actor.deltaangle(pawn.Angle,pawn.AngleTo(self,true)))<25 && pawn.CheckSight(self))
            {watching=true;break;}
        }
        double pulse=1.+sin(Age*5)*.035+(watching?.045:0);
        Scale=(pulse,pulse);
        Roll=Age*(Kind>20?.45:.8);
        if(Age%(watching?3:6)==0)
        {
            double angle=Age*7+Kind*21;
            for(int i=0;i<2;i++)
            {
                double a=angle+i*180;
                A_SpawnParticle(GlowColor(Kind),SPF_FULLBRIGHT|SPF_FACECAMERA,14,watching?2.8:1.9,a,
                    cos(a)*18,sin(a)*18,24+sin(a*2)*8,0,0,.2,0,0,.005,.8,.055,-.05);
            }
        }
    }
    void PickupBurst()
    {
        for(int i=0;i<20;i++)
        {
            double a=i*18;
            A_SpawnParticle(GlowColor(Kind),SPF_FULLBRIGHT|SPF_FACECAMERA,24,3,a,
                cos(a)*8,sin(a)*8,24,cos(a)*1.5,sin(a)*1.5,.4,0,0,.01,1,.04,-.07);
        }
    }
    Default { Radius 16; Height 32; +COUNTITEM +FLOATBOB +NOGRAVITY +ROLLSPRITE +ROLLCENTER +INTERPOLATEANGLES +FORCEXYBILLBOARD }
    States { Spawn: TSPH A -1 Bright; Stop; }
}
class TuinBerserkDrop : TuinSphereDrop
{
    override void BeginPlay()
    {
        Super.BeginPlay();Kind=Random[TuinBerserk](21,36);Configure();
    }
    override void Configure()
    {
        Frame=clamp(Kind-21,0,15);Tics=-1;
        SetTag(TuinSpherePower.PowerName(Kind).." BERSERK");
        A_AttachLight('TuinSphereGlow',DynamicLight.PulseLight,GlowColor(Kind),30,52,DynamicLight.LF_ATTENUATE,(0,0,24),.7);
    }
    override void Tick()
    {
        Super.Tick();
        if(Age%5==0)
        {
            double a=Age*23;
            A_SpawnParticle(GlowColor(Kind),SPF_FULLBRIGHT|SPF_FACECAMERA,20,2.4,a,
                cos(a)*10,sin(a)*10,24,0,0,.7,0,0,.015,.9,.045,-.06);
        }
    }
    States { Spawn: TBRK A -1 Bright; Stop; }
}
class TuinSphereVeil : PowerInvisibility
{
    Default { Powerup.Duration -60; }
}
class TuinSphereArmorPoint : BasicArmorBonus
{
    Default { Armor.SaveAmount 1; Armor.MaxSaveAmount 100; +INVENTORY.IGNORESKILL }
}
