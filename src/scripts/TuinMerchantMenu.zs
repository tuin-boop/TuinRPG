class TuinRPGMerchantMenu : OptionMenu
{
    int Selected;
    bool Finale,Confirming;
    String Identity;
    TextureID Portrait;
    TuinJohnShopNPC Merchant;
    double OpenMS;
    override void Init(Menu parent,OptionMenuDescriptor desc)
    {
        Super.Init(parent,desc);OpenMS=MSTimeF();
        let h=TuinRPGHandler(EventHandler.Find('TuinRPGHandler'));
        let d=TuinRPGHandler.GetPlayerData(players[consoleplayer].mo);
        Merchant=d && d.ShopMerchant?d.ShopMerchant:h?h.JohnMerchant:null;
        Identity=Merchant is 'TuinCarmackShopNPC'?"JOHN CARMACK":"JOHN ROMERO";
        Portrait=TexMan.CheckForTexture(Identity=="JOHN CARMACK"?"graphics/TuinCarmackPortrait.png":"graphics/TuinJohnPortrait.png",TexMan.Type_Any);
        for(int i=0;i<int(desc.mItems.Size());i++)
        {let item=OptionMenuItem(desc.mItems[i]);if(item && item.mLabel=="TAKE JOHN'S HAND (GO TO NEXT LEVEL)")Finale=true;}
        int mode=TuinRPGHandler.CVInt('tuin_menu_time_mode',0);
        if(mode==1)menuactive=Menu.On;else if(mode==2)menuactive=Menu.OnNoPause;
    }
    TuinShopOffer Offer(int slot)
    {return Merchant && slot>=0 && slot<2?Merchant.Offers[slot]:null;}
    String RowName(int row)
    {
        if(row<2){let offer=Offer(row);return offer?offer.Label():row==0?"NO SPECIAL WEAPON TODAY":"NO SPECIAL ARMOR TODAY";}
        String names[6]={"MEDKIT / +25 HEALTH","AMMO REFILL / +25% EACH","SMALL RANDOM AMMO CACHE","ARMOR PLATES / +25 ARMOR","BACKPACK","WEAPON VARIANT GAMBLE"};
        return names[clamp(row-2,0,5)];
    }
    int Price(int row)
    {
        if(row<2){let offer=Offer(row);return offer?offer.Price:0;}
        int prices[6]={10,100,10,20,50,150};return prices[clamp(row-2,0,5)];
    }
    void Reserve()
    {
        if(Selected<2 && Offer(Selected) && !Offer(Selected).Sold)
            EventHandler.SendNetworkEvent("tuin_shop_reserve",Selected);
    }
    void Choose()
    {
        if(Selected<2)
        {
            let offer=Offer(Selected);if(!offer || offer.Sold)return;
            if(!Confirming){Confirming=true;return;}
            Confirming=false;EventHandler.SendNetworkEvent("tuin_shop_buy",Selected+7);return;
        }
        if(Selected<8){EventHandler.SendNetworkEvent("tuin_shop_buy",Selected-1);return;}
        Name events[6]={'tuin_shop_talk','tuin_shop_tip','tuin_shop_fact','tuin_john_what_now','tuin_john_whats_next','tuin_john_travel'};
        if(Selected>=12 && !Finale)return;
        if(Selected==13)
        {
            // Preserve the existing travel confirmation flow.
            for(int i=0;i<int(mDesc.mItems.Size());i++)
            {
                let item=OptionMenuItem(mDesc.mItems[i]);
                if(item && item.mLabel=="TAKE JOHN'S HAND (GO TO NEXT LEVEL)")
                {mDesc.mSelectedItem=i;Super.MenuEvent(MKEY_Enter,false);return;}
            }
        }
        else EventHandler.SendNetworkEvent(events[clamp(Selected-8,0,5)]);
    }
    int Hit(double x,double y)
    {
        double w=Screen.GetWidth(),h=Screen.GetHeight();
        if(x>=w*.11 && x<=w*.50 && y>=h*.21 && y<h*.65)
        {int row=int((y-h*.21)/(h*.055));if(row<8)return row;}
        for(int i=0;i<(Finale?6:4);i++)
        {
            double bx=w*(.11+(i%2)*.20),by=h*(.70+(i/2)*.058);
            if(x>=bx && x<bx+w*.19 && y>=by && y<by+h*.047)return i+8;
        }
        if(x>=w*.55 && x<w*.71 && y>=h*.635 && y<h*.69)return 20;
        if(x>=w*.73 && x<w*.89 && y>=h*.635 && y<h*.69)return 21;
        return -1;
    }
    override bool OnUIEvent(UiEvent ev)
    {
        if(ev.Type==UiEvent.Type_Char && (ev.KeyChar==114 || ev.KeyChar==82))
        {if(!Confirming)Reserve();return true;}
        if(ev.Type==UiEvent.Type_MouseMove || ev.Type==UiEvent.Type_LButtonDown)
        {
            int hit=Hit(ev.MouseX,ev.MouseY);
            if(!Confirming && hit>=0 && hit<14)Selected=hit;
            if(ev.Type==UiEvent.Type_LButtonDown)
            {
                if(Confirming){if(hit==20)Choose();else if(hit==21)Confirming=false;}
                else if(hit==21)Reserve();else if(hit>=0)Choose();
            }
            return true;
        }
        return Super.OnUIEvent(ev);
    }
    override bool MenuEvent(int key,bool controller)
    {
        if(Confirming)
        {if(key==MKEY_Back)Confirming=false;else if(key==MKEY_Enter)Choose();return true;}
        if(key==MKEY_Enter){Choose();return true;}
        if(key==MKEY_Right && Selected<2){Reserve();return true;}
        if(key==MKEY_Up || key==MKEY_Down)
        {int count=Finale?14:12;Selected=(Selected+count+(key==MKEY_Up?-1:1))%count;return true;}
        return Super.MenuEvent(key,controller);
    }
    void Text(String text,double x,double y,int ink,double scale,double width=0)
    {
        Font f=Font.GetFont('TinyBaby');
        if(width>0)scale=min(scale,width/max(1,f.StringWidth(text)));
        Screen.DrawText(f,ink,x,y,text,DTA_ScaleX,scale,DTA_ScaleY,scale);
    }
    void Detail(String text,int row,int ink=Font.CR_WHITE)
    {
        double w=Screen.GetWidth(),h=Screen.GetHeight(),s=min(w/1100.,h/750.);
        Text(text,w*.565,h*(.278+row*.027),ink,1.25*s,w*.31);
    }
    override void Drawer()
    {
        double w=Screen.GetWidth(),h=Screen.GetHeight(),s=min(w/1100.,h/750.);
        double fade=min(1.,(MSTimeF()-OpenMS)/180.);
        Font f=Font.GetFont('TinyBaby');Actor pawn=players[consoleplayer].mo;
        let d=TuinRPGHandler.GetPlayerData(pawn);
        Screen.Dim(Color(3,10,20),.97*fade,int(w*.08),int(h*.07),int(w*.84),int(h*.87));
        TuinRunArt.Title(Identity.." / TRADER",Font.CR_LIGHTBLUE,w*.11,h*.11,2.1*s,-2,fade,MSTimeF()/1000.);
        Text(String.Format("YOUR GOLD: %d",TuinRPGHandler.CoinBalance(pawn)),w*.68,h*.12,Font.CR_GOLD,1.7*s,w*.21);
        Text("INVENTORY / SELECT TO INSPECT",w*.11,h*.177,Font.CR_LIGHTBLUE,1.1*s);
        for(int i=0;i<8;i++)
        {
            double y=h*(.21+i*.055);let offer=i<2?Offer(i):null;
            Screen.Dim(i==Selected?Color(22,57,85):Color(8,25,42),1,int(w*.11),int(y),int(w*.39),int(h*.048));
            int ink=offer?offer.Ink():i<2?Font.CR_GRAY:Font.CR_WHITE;
            Text(RowName(i),w*.12,y+5*s,ink,1.35*s,w*.365);
            String status=offer && offer.Sold?"SOLD OUT":i<2 && !offer?"CHECK ANOTHER MERCHANT":String.Format("%d GOLD",Price(i));
            if(offer && offer.ReservedBy>0)status=status..(offer.ReservedBy==consoleplayer+1?" / RESERVED FOR YOU":" / RESERVED");
            Text(status,w*.12,y+20*s,Font.CR_GOLD,1.0*s,w*.36);
        }
        Screen.Dim(Color(8,25,42),1,int(w*.55),int(h*.21),int(w*.34),int(h*.405));
        let viewed=Selected<2?Offer(Selected):null;
        String name=Selected<8?RowName(Selected):"CONVERSATION";
        TuinWeaponTraits.FluidText(f,viewed?viewed.Ink():Font.CR_LIGHTBLUE,w*.565,h*.23,name,1.8*s,w*.31,
            viewed && (viewed.WeaponOffer?viewed.Quality==6:viewed.ArmorRarity==4),viewed!=null,false,
            viewed?(viewed.WeaponOffer?viewed.Quality:TuinEquipment.Quality(viewed.ArmorRarity)):2);
        if(viewed && viewed.WeaponOffer)
        {
            Detail(String.Format("%s / ITEM LEVEL %d",TuinRPGHandler.WeaponQualityName(viewed.Quality),viewed.ItemLevel),0,viewed.Ink());
            int current=d?d.FindEquippedVariant(viewed.WeaponType):-1;
            int oldPower=current>=0?d.VariantPowerPercent[current]+TuinRPGHandler.WeaponItemLevelPowerPercent(d.VariantItemLevel[current]):0;
            int power=viewed.Power+TuinRPGHandler.WeaponItemLevelPowerPercent(viewed.ItemLevel);
            Detail(String.Format("DAMAGE +%d%% / %+d VS EQUIPPED",power,power-oldPower),1,Font.CR_YELLOW);
            Detail(String.Format("FIRE SPEED +%d%% / CURRENT +%d%%",viewed.Haste,current>=0?d.VariantHastePercent[current]:0),2);
            Detail(String.Format("CRITICAL +%d%%",TuinRPGHandler.WeaponCriticalPercent(viewed.AffixFlags,viewed.Quality,viewed.ItemLevel)),3);
            Detail(String.Format("LEECH %d%% / EXECUTION +%d%%",viewed.Leech,viewed.Execution),4,Font.CR_GREEN);
            Detail(String.Format("KILL XP +%d%%",viewed.XP),5);
            int row=6;
            for(int t=0;t<16;t++)if(viewed.AffixFlags & TuinWeaponTraits.Bit(t))
            {Detail(TuinWeaponTraits.Description(t,viewed.Quality),row++,Font.CR_CYAN);}
            Detail(current>=0?"REPLACES EQUIPPED VARIANT / OLD ONE DROPS":"ADDS WEAPON TO YOUR ARSENAL",11,Font.CR_GRAY);
        }
        else if(viewed)
        {
            Detail(TuinEquipment.TierName(viewed.ArmorRarity).." BODY ARMOR",0,viewed.Ink());
            Detail(String.Format("ARMOR %d / ABSORBS %d%%",viewed.ArmorMaximum,int(viewed.Protection*100+.5)),1,Font.CR_GOLD);
            Detail(TuinEquipment.Effect(0,viewed.ArmorKind,viewed.ArmorRarity),2);
            Detail(TuinEquipment.Signature(0,viewed.ArmorRarity),3,viewed.Ink());
            let gear=TuinEquipment.Get(pawn);let armor=BasicArmor(pawn.FindInventory('BasicArmor'));
            Detail("CURRENT: "..(gear?TuinEquipment.FullName(0,gear.Kind[0],gear.Rarity[0]):"STANDARD ARMOR"),5);
            Detail(String.Format("ARMOR %d / ABSORBS %d%%",armor?armor.Amount:0,armor?int(armor.SavePercent*100+.5):0),6);
            if(gear && gear.Kind[0]>0)Detail(TuinEquipment.Effect(0,gear.Kind[0],gear.Rarity[0]),7);
            Detail(String.Format("SWAP: %+d ARMOR POINTS",viewed.ArmorMaximum-(armor?armor.Amount:0)),9,Font.CR_GREEN);
            Detail("AUTO-EQUIPS / OLD ARMOR DROPS SAFELY",11,Font.CR_GRAY);
        }
        else if(Selected>=2 && Selected<8)
        {
            String descriptions[6]={"Restore up to 25 health, up to your normal maximum.","Refill each carried ammo type by 25% of its capacity.","Refill one random carried ammo type by 5-10%.","Restore 25 armor, up to your armor's capacity.","Increase your ammo carrying capacity.","Roll an Uncommon-or-better variant for an owned weapon."};
            Detail(descriptions[Selected-2],1);
            Detail("YOU ONLY PAY WHEN THE PURCHASE SUCCEEDS",4,Font.CR_GREEN);
        }
        else Detail(Selected<2?"SPECIAL STOCK IS OCCASIONAL / NO REROLL ON REOPEN":"ASK ABOUT YOUR RUN, LORE OR WHAT COMES NEXT",2,Font.CR_GRAY);
        Screen.Dim(Color(18,65,75),1,int(w*.55),int(h*.635),int(w*.16),int(h*.05));
        Screen.Dim(Color(22,45,65),1,int(w*.73),int(h*.635),int(w*.16),int(h*.05));
        Text(Confirming?"CONFIRM PURCHASE":"BUY / ENTER",w*.56,h*.651,Font.CR_WHITE,1.2*s,w*.14);
        Text(Confirming?"CANCEL / ESC":"RESERVE / R",w*.74,h*.651,Font.CR_CYAN,1.2*s,w*.14);
        if(Confirming)Detail(String.Format("CONFIRM: SPEND %d GOLD?",Price(Selected)),10,Font.CR_ORANGE);
        String chats[6]={"TALK","RPG TIP","DOOM LORE","WHAT NOW?","WHAT COMES NEXT?","LEAVE WITH JOHN"};
        for(int i=0;i<(Finale?6:4);i++)
        {
            double x=w*(.11+(i%2)*.20),y=h*(.70+(i/2)*.058);
            Screen.Dim(Selected==i+8?Color(22,57,85):Color(8,25,42),1,int(x),int(y),int(w*.19),int(h*.047));
            Text(chats[i],x+8*s,y+10*s,Font.CR_WHITE,1.2*s,w*.175);
        }
        if(Portrait.IsValid())Screen.DrawTexture(Portrait,false,w*.55,h*.725,DTA_DestWidthF,84*s,DTA_DestHeightF,84*s);
        String dialogue=d && d.ShopDialogue.Length()?d.ShopDialogue:"John: Browse my stock. The good stuff is worth saving for.";
        dialogue.Replace("John:",Identity..":");
        BrokenLines lines=f.BreakLines(dialogue,int(w*.24/(1.15*s)));
        for(int i=0;i<min(6,lines.Count());i++)Text(lines.StringAt(i),w*.64,h*.725+i*14*s,Font.CR_WHITE,1.15*s,w*.24);
        Text("UP/DOWN: SELECT / ENTER: BUY / R: RESERVE ONE / ESC: BACK",w*.11,h*.905,Font.CR_GRAY,1.05*s,w*.78);
        let cacheHandler=TuinRPGHandler(EventHandler.Find('TuinRPGHandler'));
        if(cacheHandler && cacheHandler.AmmoCacheFX)cacheHandler.AmmoCacheFX.Draw();
    }
}
