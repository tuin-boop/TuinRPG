class TuinAmmoCacheReceipt : Object play
{
    class<Ammo> Kind;
    int Added,Before,After,Serial;
}
class TuinAmmoFlight : Object ui
{
    class<Ammo> Kind;
    TextureID Icon;
    String Name;
    int Added,Packets;
    double StartMS;
    Vector2 Origin;
    double Age(){return max(0.,(MSTimeF()-StartMS)/1000.);}
    int Unarrived(double age)
    {
        int left=0;
        for(int p=0;p<Packets;p++)if(age<.10+p*.035+.48)
            left+=Added/Packets+(p<Added%Packets?1:0);
        return left;
    }
}
class TuinAmmoCacheFX : Object ui
{
    Array<TuinAmmoFlight> Flights;
    Shape2DTransform Transform;
    static double HudScale()
    {
        double w=Screen.GetWidth(),h=Screen.GetHeight();
        return min(min(w/1400.,h/900.)*clamp(TuinRPGHandler.CVFloat('tuin_hud_scale',1.5)/1.5,.7,1.5),w/1000.);
    }
    void Start(TuinAmmoCacheReceipt receipt)
    {
        if(!receipt || !receipt.Kind || receipt.Added<=0)return;
        if(Flights.Size()>=8)Flights.Delete(0);
        let flight=new('TuinAmmoFlight');flight.Kind=receipt.Kind;flight.Added=receipt.Added;
        flight.Packets=clamp(receipt.Added,1,8);flight.StartMS=MSTimeF();
        let def=GetDefaultByType(receipt.Kind);flight.Icon=def.Icon;
        flight.Name=receipt.Kind is 'Clip'?"BULLETS":receipt.Kind is 'Shell'?"SHELLS":
            receipt.Kind is 'RocketAmmo'?"ROCKETS":receipt.Kind is 'Cell'?"CELLS":
            receipt.Kind is 'ID24Fuel'?"FUEL":def.GetTag(def.GetClassName()).MakeUpper();
        bool shop=Menu.GetCurrentMenu() is 'TuinRPGMerchantMenu';
        flight.Origin=(Screen.GetWidth()*(shop?.35:.60),Screen.GetHeight()*(shop?.452:.45));
        Flights.Push(flight);
    }
    int ShownAmount(Ammo ammo)
    {
        if(!ammo)return 0;int remaining=0;
        for(int i=0;i<int(Flights.Size());i++)if(Flights[i].Kind==ammo.GetClass())remaining+=Flights[i].Unarrived(Flights[i].Age());
        return max(0,ammo.Amount-remaining);
    }
    bool Held(class<Ammo> kind)
    {
        Actor pawn=players[consoleplayer].mo;if(!pawn || !pawn.player || !pawn.player.ReadyWeapon)return false;
        let weapon=pawn.player.ReadyWeapon;
        return TuinRPGHandler.CVInt('tuin_modern_hud',1) && weapon.AmmoType1 && pawn.FindInventory(weapon.AmmoType1)==pawn.FindInventory(kind);
    }
    Vector2 Destination(class<Ammo> kind)
    {
        double w=Screen.GetWidth(),h=Screen.GetHeight(),s=HudScale();
        if(Held(kind))return (w-192*s,h-44*s);
        int row=kind is 'Clip'?0:kind is 'Shell'?1:kind is 'RocketAmmo'?2:kind is 'Cell'?3:4;
        return (w-190*s,h-(132+row*27)*s);
    }
    Vector2 Curve(Vector2 start,Vector2 finish,double progress,double scale)
    {
        double t=clamp(progress,0.,1.);double ease=t*t*(3-2*t);
        Vector2 bend=(start.X+(finish.X-start.X)*.55,min(start.Y,finish.Y)-65*scale);
        return start*((1-ease)*(1-ease))+bend*(2*(1-ease)*ease)+finish*(ease*ease);
    }
    void DrawIcon(TextureID icon,Vector2 position,double size,double alpha,double angle=0)
    {
        if(alpha<=0)return;
        if(!Transform)Transform=new('Shape2DTransform');
        Transform.From2D(cos(angle),-sin(angle),sin(angle),cos(angle),position.X,position.Y);Screen.SetTransform(Transform);
        if(icon.IsValid())Screen.DrawTexture(icon,false,-size*.5,-size*.5,DTA_DestWidthF,size,DTA_DestHeightF,size,
            DTA_LeftOffset,0,DTA_TopOffset,0,DTA_Alpha,alpha);
        else Screen.DrawText("TINYBABY",Font.CR_GOLD,-size*.25,-size*.25,"+",DTA_ScaleX,size/12.,DTA_ScaleY,size/12.,DTA_Alpha,alpha);
        Screen.ClearTransform();
    }
    void Draw()
    {
        double s=HudScale();Actor pawn=players[consoleplayer].mo;if(!pawn)return;
        Array<class<Ammo> > badges;
        for(int i=int(Flights.Size())-1;i>=0;i--)
        {
            let flight=Flights[i];double age=flight.Age();
            if(age>1.55){Flights.Delete(i);continue;}
            Vector2 target=Destination(flight.Kind);double fade=1-clamp((age-1.10)/.45,0.,1.);
            for(int p=0;p<flight.Packets;p++)
            {
                double travel=(age-.10-p*.035)/.48;if(travel<0 || travel>=1)continue;
                Vector2 start=flight.Origin+(cos(p*137)*12*s,sin(p*137)*8*s);
                Vector2 at=Curve(start,target,travel,s);double size=(24-7*travel)*s;
                DrawIcon(flight.Icon,Curve(start,target,max(0.,travel-.08),s),size,.20,18*(1-travel));
                DrawIcon(flight.Icon,at,size,1.,18*(1-travel));
            }
            if(age<.65)Screen.DrawText("TINYBABY",Font.CR_GOLD,flight.Origin.X,flight.Origin.Y-25*s-age*18*s,
                String.Format("+%d %s",flight.Added,flight.Name),DTA_ScaleX,1.35*s,DTA_ScaleY,1.35*s,DTA_Alpha,1-age/.65);
            bool duplicate=false;for(int b=0;b<int(badges.Size());b++)if(badges[b]==flight.Kind)duplicate=true;
            if(duplicate)continue;badges.Push(flight.Kind);
            let ammo=Ammo(pawn.FindInventory(flight.Kind));
            double impact=clamp((age-.55)/.12,0.,1.)*(1-clamp((age-.78)/.25,0.,1.));
            if(!Held(flight.Kind))
            {
                Screen.Dim(Color(3,10,20),.94*fade,int(target.X-16*s),int(target.Y-13*s),int(180*s),int(25*s));
                Screen.Dim(Color(240,190,55),fade*impact*.45,int(target.X-15*s),int(target.Y-13*s),int(175*s),int(25*s));
                DrawIcon(flight.Icon,target,20*s,fade);
                Screen.DrawText("TINYBABY",Font.CR_GOLD,target.X+18*s,target.Y-5*s,
                    String.Format("%s %d",flight.Name,ShownAmount(ammo)),DTA_ScaleX,1.15*s,DTA_ScaleY,1.15*s,DTA_Alpha,fade);
            }
            else Screen.DrawText("TINYBABY",Font.CR_GREEN,target.X-10*s,target.Y-62*s,
                String.Format("+%d %s",flight.Added,flight.Name),DTA_ScaleX,1.15*s,DTA_ScaleY,1.15*s,DTA_Alpha,fade);
        }
    }
}
