// Gameplay reports what actually happened; the HUD owns all presentation/easing.
class TuinBonusNotice : Object play
{
    String Key,Title,Unit,Detail;
    int Value,ExpiresAt,Serial,Changed;
    int PendingValue,NextBatch,FirstGain;
    bool Quiet;
}
class TuinBonusFeedback : Inventory
{
    Array<TuinBonusNotice> Notices;
    String Map;
    clearscope static TuinBonusFeedback Get(Actor pawn)
    {return pawn?TuinBonusFeedback(pawn.FindInventory('TuinBonusFeedback')):null;}
    clearscope static bool RoutineAttack(String key,String title)
    {
        // Per-target conditions already belong in inspection. Reserve combat
        // lettering for changing stacks, timed boosts and important activations.
        if(key=="trait_hunter" || key=="gear_hunt" || key=="trait_execution")return true;
        return key=="power_damage" && (title=="FIRST BLOOD" || title=="EXECUTIONER" ||
            title=="SKULL CRUSHER" || title=="ARMOR RENDER" || title=="PREDATOR");
    }
    static void Show(Actor pawn,String key,String title,int amount,String unit,int duration=70,bool pulse=false,bool add=false,String detail="")
    {
        if(RoutineAttack(key,title))return;
        if(!pawn || !pawn.player || pawn.Health<=0 || amount<=0)return;
        let feed=Get(pawn);if(!feed)feed=TuinBonusFeedback(pawn.GiveInventoryType('TuinBonusFeedback'));
        if(!feed)return;
        if(feed.Map!=level.MapName){feed.Notices.Clear();feed.Map=level.MapName;}
        bool resource=add && (unit=="HP" || unit=="ARMOR" || unit=="AMMO" || unit=="COINS");
        if(resource)
        {
            // Leech, regeneration and kill rewards share one summary per resource.
            key="sustain_"..unit;
            title=unit=="HP"?"HEALING":unit=="ARMOR"?"ARMOR RESTORED":unit=="AMMO"?"AMMO RECOVERED":"BONUS COINS";
        }
        TuinBonusNotice notice;
        int oldest=0;
        for(int i=0;i<int(feed.Notices.Size());i++)
        {
            if(feed.Notices[i].Key==key){notice=feed.Notices[i];break;}
            let candidate=feed.Notices[i];let previous=feed.Notices[oldest];
            int candidateEnd=candidate.PendingValue>0?max(candidate.ExpiresAt,max(candidate.NextBatch,candidate.FirstGain+175)):candidate.ExpiresAt;
            int previousEnd=previous.PendingValue>0?max(previous.ExpiresAt,max(previous.NextBatch,previous.FirstGain+175)):previous.ExpiresAt;
            if(candidateEnd<previousEnd)oldest=i;
        }
        if(!notice)
        {
            notice=new('TuinBonusNotice');
            if(feed.Notices.Size()<12)feed.Notices.Push(notice);else feed.Notices[oldest]=notice;
        }
        if(resource)
        {
            notice.Key=key;notice.Title=title;notice.Unit=unit;notice.Quiet=true;
            if(notice.PendingValue==0)notice.FirstGain=level.time;
            notice.PendingValue+=amount;
            if(notice.NextBatch==0)notice.NextBatch=level.time+70;
            return;
        }
        bool quiet=key=="gear_resist" || key=="trait_bulwark" || key=="power_reflect" || key=="gear_reflect" || key=="gear_frost" || (key=="power_defense" && duration<=70);
        // Routine hit effects announce once per six seconds, not once per pellet.
        if(quiet && notice.Title==title && notice.Changed>0 && level.time-notice.Changed<210)return;
        notice.Quiet=quiet;
        bool active=notice.ExpiresAt>level.time;
        int value=add && active?notice.Value+amount:amount;
        if(!active || notice.Value!=value || notice.Title!=title || (pulse && level.time-notice.Changed>=7))
        {notice.Serial++;notice.Changed=level.time;}
        notice.Key=key;notice.Title=title;notice.Value=value;notice.Unit=unit;notice.Detail=detail;
        notice.ExpiresAt=level.time+max(1,duration);
    }
    static void ClearPower(Actor pawn)
    {
        let feed=Get(pawn);if(!feed)return;
        for(int i=0;i<int(feed.Notices.Size());i++)if(feed.Notices[i].Key.Left(6)=="power_")feed.Notices[i].ExpiresAt=0;
    }
    override void Tick()
    {
        Super.Tick();if(!Owner || Owner.Health<=0)return;
        if(Map!=level.MapName){Notices.Clear();self.Map=level.MapName;return;}
        for(int i=0;i<int(Notices.Size());i++)
        {
            if(RoutineAttack(Notices[i].Key,Notices[i].Title)){Notices[i].ExpiresAt=0;continue;}
            let notice=Notices[i];if(notice.PendingValue<=0 || level.time<notice.NextBatch)continue;
            int minimum=notice.Unit=="COINS"?10:notice.Unit=="AMMO"?3:5;
            // Tiny passive ticks may gather for five seconds; larger gains batch
            // every three seconds. Display amounts always equal actual gains.
            if(notice.PendingValue<minimum && level.time-notice.FirstGain<175)continue;
            notice.Value=notice.PendingValue;notice.PendingValue=0;
            notice.ExpiresAt=level.time+52;notice.NextBatch=level.time+105;
            notice.Serial++;notice.Changed=level.time;
        }
    }
    clearscope static int Armor(Actor pawn)
    {let armor=pawn?pawn.FindInventory('BasicArmor'):null;return armor?armor.Amount:0;}
    static void Gains(Actor pawn,String key,String title,int health,int armor)
    {
        if(!pawn)return;
        Show(pawn,key.."_hp",title,pawn.Health-health,"HP",70,true,true);
        Show(pawn,key.."_armor",title,Armor(pawn)-armor,"ARMOR",70,true,true);
    }
    Default { Inventory.MaxAmount 1; +INVENTORY.UNDROPPABLE +INVENTORY.UNCLEARABLE +INVENTORY.KEEPDEPLETED }
}
