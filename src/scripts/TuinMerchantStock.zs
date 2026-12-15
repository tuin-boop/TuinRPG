class TuinShopOffer : Object play
{
    bool WeaponOffer,Sold;
    int Price,ReservedBy,ID,ItemLevel,Quality,AffixFlags,Haste,Power,Leech,Execution,XP;
    class<Weapon> WeaponType;
    int ArmorKind,ArmorRarity,ArmorMaximum;
    double Protection;
    clearscope String Label()
    {
        return WeaponOffer?TuinRPGHandler.WeaponVariantName(WeaponType,AffixFlags,Quality,ID):
            TuinEquipment.FullName(0,ArmorKind,ArmorRarity);
    }
    clearscope int Ink(){return WeaponOffer?TuinRPGHandler.WeaponQualityFontColor(Quality):TuinEquipment.Ink(ArmorRarity);}
    static TuinShopOffer RollWeapon(Actor pawn)
    {
        let h=TuinRPGHandler(EventHandler.Find('TuinRPGHandler'));if(!h)return null;
        class<Weapon> type=h.PickDropWeapon(pawn);if(!type)return null;
        let d=TuinRPGHandler.GetPlayerData(pawn);
        int roll=Random[TuinShopStock](0,99);
        int quality=roll<50?2:roll<75?3:roll<90?4:roll<99?5:6;
        // Roll through the same pipeline as loot, without a world-drop announcement.
        let temp=TuinWeaponDrop(Actor.Spawn('TuinWeaponDrop',pawn.Pos,NO_REPLACE));if(!temp)return null;
        temp.WeaponType=type;temp.VariantID=++h.NextLootID;temp.ItemLevel=d?max(1,d.PlayerLevel):1;temp.Quality=quality;
        h.RollWeaponAffixes(temp,temp.ItemLevel,quality);
        let offer=new('TuinShopOffer');offer.WeaponOffer=true;offer.ID=temp.VariantID;offer.WeaponType=type;
        offer.ItemLevel=temp.ItemLevel;offer.Quality=quality;offer.AffixFlags=temp.AffixFlags;
        offer.Haste=temp.HastePercent;offer.Power=temp.PowerPercent;offer.Leech=temp.LeechPercent;
        offer.Execution=temp.ExecutionPercent;offer.XP=temp.ProsperityPercent;
        int prices[7]={0,0,400,650,1000,1600,2500};offer.Price=prices[quality]+offer.ItemLevel*15;
        temp.Destroy();return offer;
    }
    static TuinShopOffer RollArmor()
    {
        let offer=new('TuinShopOffer');offer.ArmorKind=TuinEquipment.RollArmor();
        int roll=Random[TuinShopStock](0,99);offer.ArmorRarity=roll<55?1:roll<80?2:roll<97?3:4;
        offer.ArmorMaximum=TuinEquipment.TierMaximum(250,offer.ArmorRarity);offer.Protection=.5;
        int prices[5]={0,350,600,1000,1800};offer.Price=prices[offer.ArmorRarity]+offer.ArmorMaximum/2;
        return offer;
    }
    static bool ReserveOne(Actor pawn,TuinJohnShopNPC merchant,int slot)
    {
        if(!pawn || !pawn.player || !merchant || slot<0 || slot>1 || pawn.Distance3D(merchant)>256)return false;
        let d=TuinRPGHandler.GetPlayerData(pawn);let offer=merchant.Offers[slot];
        if(!d || !offer || offer.Sold)return false;
        int customer=pawn.PlayerNumber()+1;
        if(offer.ReservedBy>0 && offer.ReservedBy!=customer){d.ShopDialogue="John: Already reserved for another customer.";return false;}
        bool release=offer.ReservedBy==customer;
        let it=ThinkerIterator.Create('TuinJohnShopNPC');TuinJohnShopNPC shop;
        while((shop=TuinJohnShopNPC(it.Next())))for(int i=0;i<2;i++)
            if(shop.Offers[i] && shop.Offers[i].ReservedBy==customer)shop.Offers[i].ReservedBy=0;
        if(!release)offer.ReservedBy=customer;
        d.ShopDialogue=release?"John: Reservation released.":"John: Reserved for you. No deposit. Come back before leaving this map.";
        return true;
    }
    bool Buy(Actor pawn,TuinJohnShopNPC merchant)
    {
        if(!pawn || !pawn.player || !merchant || Sold)return false;
        let h=TuinRPGHandler(EventHandler.Find('TuinRPGHandler'));let d=TuinRPGHandler.GetPlayerData(pawn);
        if(!h || !d)return false;
        if(ReservedBy>0 && ReservedBy!=pawn.PlayerNumber()+1){d.ShopDialogue="John: That one is reserved for another customer.";return false;}
        if(h.CoinBalance(pawn)<Price){d.ShopDialogue=String.Format("John: This costs %d coins. You can reserve it for later.",Price);return false;}
        if(WeaponOffer)
        {
            int existing=d.FindEquippedVariant(WeaponType);
            if(existing<0 && (d.WeaponVariantCount>=64 || d.CountVariantsFor(WeaponType)>0))
            {d.ShopDialogue="John: Your arsenal has no room for this weapon.";return false;}
            if(existing>=0)
            {
                h.SpawnStoredWeaponDrop(pawn.Pos+(0,0,8),d,existing);
                d.ReplaceWeaponVariant(existing,ID,ItemLevel,Quality,AffixFlags,Haste,Power,Leech,Execution,XP);
            }
            else if(!d.AddWeaponVariant(ID,WeaponType,ItemLevel,Quality,AffixFlags,Haste,Power,Leech,Execution,XP))return false;
            if(!pawn.FindInventory(WeaponType))pawn.GiveInventory(WeaponType,1);
        }
        else
        {
            let gear=TuinEquipment.Ensure(pawn);if(!gear)return false;
            let drop=TuinGearDrop(Actor.Spawn('TuinGearDrop',pawn.Pos,NO_REPLACE));if(!drop)return false;
            drop.Slot=0;drop.Kind=ArmorKind;drop.Rarity=ArmorRarity;drop.Maximum=ArmorMaximum;
            drop.Durability=ArmorMaximum;drop.Protection=Protection;drop.Configure();gear.Equip(drop);
        }
        h.SpendCoins(pawn,Price);Sold=true;ReservedBy=0;
        d.ShopDialogue="John: "..Label().." is yours. Your old equipped piece drops safely when replaced.";
        h.SetLootNotification(pawn.PlayerNumber(),"PURCHASED "..Label(),WeaponOffer?Quality:TuinEquipment.Quality(ArmorRarity));
        return true;
    }
}
class TuinShopArmorPlate : BasicArmorBonus
{
    Default { Armor.SaveAmount 25; Armor.MaxSaveAmount 200; +INVENTORY.IGNORESKILL }
}
