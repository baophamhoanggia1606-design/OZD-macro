#Requires AutoHotkey v2.0
#SingleInstance Force
try DllCall("User32\SetThreadDpiAwarenessContext","Ptr",-4,"Ptr")
dataDir := EnvGet("LOCALAPPDATA") "\RobloxLuyen"
DirCreate dataDir
SetWorkingDir dataDir
InstallResources()
CoordMode "Mouse", "Client"
CoordMode "Pixel", "Client"
trainInterval := 55
macroButtonDown := false
running := false
waiting := ""
locked := Map()
modes := Map()
switches := Map()
defaultDevice := A_ScreenWidth = 1920 && A_ScreenHeight = 1080 ? "Laptop" : "PC"
device := IniRead("positions.ini","settings","device",defaultDevice)
if device != "Laptop"
    device := "PC"
panel := Gui(, "OZD 1.2")
panel.BackColor := "000000"
panel.SetFont("s23 Bold c25D8EF","Segoe UI")
panel.AddText("x0 y2 w704 h46 Center","OZD 1.2")
mainTab := Action("x28 y50 w82 h28","Main","212121","FFFFFF",SelectPage.Bind("Main"))
creditTab := Action("x112 y50 w82 h28","Credit","212121","FFFFFF",SelectPage.Bind("Credit"))
panel.SetFont("s10 Norm cCEDEE4")
footer := panel.AddText("x28 y554 w648 h27 Center","Hãy đặt ngôn ngữ trong game thành tiếng Anh (English).")
permanent := Map()
for control in panel
    permanent[control.Hwnd] := true
Card(28,88,648,155)
Heading(48,104,"Điều khiển")
panel.SetFont("s10 Norm cB3C4D2")
status := panel.AddText("x48 y139 w606 h33 Background000000","Sẵn sàng")
Action("x48 y183 w196 h40","Bắt đầu (F1)","42DFF0","102026", StartGame)
Action("x254 y183 w196 h40","Tạm dừng (F2)","344454","F4F8FA", StopGame)
Action("x460 y183 w196 h40","Dừng hẳn (F3)","452E38","FFBDC6", ResetGame)
Card(28,261,250,244,20)
Heading(48,279,"Chế độ tự động")
for row, item in [["train","Tự click luyện"],["ad","Xem quảng cáo"],["rebirth","Tự Rebirth"]] {
    key := item[1], y := 329 + (row-1)*54
    modes[key] := IniRead("positions.ini","modes",key,key="train" ? 1 : 0) = 1
    panel.SetFont("s11 Norm cE8F0F5")
    panel.AddText("x48 y" y " w140 h34 +0x200 Background000000",item[2])
    switches[key] := Action("x189 y" y " w72 h34","","344454","FFFFFF",ToggleMode.Bind(key))
    PaintSwitch(key)
}
Card(290,261,386,244,20)
Heading(310,279,"Cấu hình thiết bị")
panel.SetFont("s11 Norm cFFFFFF")
panel.AddText("x310 y329 w330 h30","Chọn máy đang chơi Roblox")
panel.SetFont("s11 Norm c000000")
devices := panel.AddDropDownList("x310 y370 w330 Choose" (device="Laptop" ? 2 : 1),["PC","Laptop"])
devices.OnEvent("Change",ChangeDevice)
panel.SetFont("s9 Norm c9FAEBF")
panel.AddText("x28 y524 w648 h27","F8   Bật / tạm dừng trong Roblox                         F9   Thoát")
mainControls := []
for control in panel {
    if !permanent.Has(control.Hwnd) {
        mainControls.Push(control)
        permanent[control.Hwnd] := true
    }
}
Card(28,88,648,417)
panel.SetFont("s18 Bold c25D8EF","Segoe UI")
panel.AddText("x48 y131 w608 h45 Center Background000000","OZD Development Team")
panel.AddText("x308 y187 w88 h2 Background25D8EF")
panel.SetFont("s11 Norm cC6C6C6")
panel.AddText("x48 y245 w608 h29 Center Background000000","Chủ macro")
panel.SetFont("s26 Bold cFFFFFF")
panel.AddText("x48 y280 w608 h60 Center Background000000","Bảo Hoàng")
creditControls := []
for control in panel {
    if !permanent.Has(control.Hwnd)
        creditControls.Push(control)
}
SelectPage("Main")
panel.OnEvent("Close", (*) => ExitApp())
panel.Show("w704 h590")
ChangeDevice(ctrl,*) {
    global device
    ResetGame()
    device := ctrl.Text
    IniWrite device,"positions.ini","settings","device"
    status.Text := device " · Nhấn F1 để bắt đầu"
}
SelectPage(name,*) {
    main := name = "Main"
    for control in mainControls
        control.Visible := main
    for control in creditControls
        control.Visible := !main
    mainTab.Opt("Background" (main ? "124553" : "212121"))
    creditTab.Opt("Background" (main ? "212121" : "124553"))
}
Card(x,y,w,h,radius := 0) {
    outer := panel.AddText("x" x " y" y " w" w " h" h " BackgroundFFFFFF")
    inner := panel.AddText("x" (x+1) " y" (y+1) " w" (w-2) " h" (h-2) " Background000000")
    if radius {
        for layer in [outer,inner] {
            rect := Buffer(16)
            DllCall("GetClientRect","ptr",layer.Hwnd,"ptr",rect)
            width := NumGet(rect,8,"int"), height := NumGet(rect,12,"int")
            diameter := Round(2*(layer = outer ? radius : radius-1)*width/(layer = outer ? w : w-2))
            WinSetRegion "0-0 W" width " H" height " R" diameter "-" diameter, layer.Hwnd
        }
    }
}
Heading(x,y,label) {
    panel.SetFont("s14 Bold cF1F7FA")
    panel.AddText("x" x " y" y " w220 h30 Background000000",label)
}
Action(pos,label,bg,fg,callback) {
    panel.SetFont("s10 Bold c" fg)
    c := panel.AddText(pos " Center +0x200 +0x100 Background" bg,label)
    rect := Buffer(16)
    DllCall("GetClientRect","ptr",c.Hwnd,"ptr",rect)
    width := NumGet(rect,8,"int"), height := NumGet(rect,12,"int")
    diameter := Round(height * (label = "" ? 1 : 0.55))
    WinSetRegion Format("0-0 W{} H{} R{}-{}",width,height,diameter,diameter), c.Hwnd
    c.OnEvent("Click",callback)
    return c
}
PaintSwitch(k) {
    c := switches[k]
    c.Opt("Background" (modes[k] ? "166454" : "354253"))
    c.Text := modes[k] ? "●   BẬT" : "○   TẮT"
}
ToggleMode(k,*) {
    global waiting
    modes[k] := !modes[k]
    IniWrite Integer(modes[k]), "positions.ini","modes",k
    PaintSwitch(k)
    if !modes[k] && ((k = "ad" && (waiting = "adReady" || waiting = "ad" || waiting = "closing")) || (k = "rebirth" && InStr(waiting,"birth")))
        waiting := ""
    if locked.Has(k)
        locked.Delete(k)
    status.Text := "Đã lưu chế độ."
}
StartGame(*) {
    global running
    if running
        return
    ToolTip()
    if !(modes["train"] || modes["ad"] || modes["rebirth"]) {
        status.Text := "Hãy bật ít nhất một chế độ."
        return
    }
    if !FocusGame()
        return
    if InStr(waiting,"birth") && locked.Has("rebirth")
        locked["rebirth"] := A_TickCount
    running := true
    status.Text := "Đang chạy"
    SetTimer TrainPulse, trainInterval, 0
    SetTimer Monitor, 600
}
StopGame(*) {
    global running, macroButtonDown
    ToolTip()
    running := false
    SetTimer TrainPulse, 0
    SetTimer Monitor, 0
    if macroButtonDown {
        SendEvent "{LButton up}"
        macroButtonDown := false
    }
    status.Text := "Đã tạm dừng"
}
ResetGame(*) {
    global waiting
    StopGame()
    waiting := ""
    locked.Clear()
    status.Text := "Đã dừng"
}
FocusGame() {
    if !WinExist("ahk_exe RobloxPlayerBeta.exe") {
        status.Text := "Hãy mở Roblox và vào trạm tập trước."
        return false
    }
    hwnd := WinExist("ahk_exe RobloxPlayerBeta.exe")
    try {
        WinActivate hwnd
        if WinWaitActive(hwnd,,2)
            return true
    } catch TargetError {
        ; Roblox may close while Windows is switching focus.
    }
    status.Text := "Cửa sổ Roblox chưa sẵn sàng."
    return false
}
F9::ExitApp
#HotIf WinActive("ahk_exe RobloxPlayerBeta.exe") || WinActive("ahk_id " panel.Hwnd)
F1::StartGame()
F2::StopGame()
#HotIf running || waiting != "" || WinActive("ahk_exe RobloxPlayerBeta.exe") || WinActive("ahk_id " panel.Hwnd)
F3::ResetGame()
#HotIf WinActive("ahk_exe RobloxPlayerBeta.exe")
F8::running ? StopGame() : StartGame()
#HotIf
GameRect(&left,&top,&w,&h) {
    left := top := w := h := 0
    hwnd := WinActive("ahk_exe RobloxPlayerBeta.exe")
    if !hwnd
        return false
    try {
        if WinGetMinMax(hwnd) = -1
            return false
        WinGetClientPos &left,&top,&w,&h,hwnd
        return w > 0 && h > 0 && WinActive(hwnd)
    } catch TargetError {
        return false
    }
}
; Coordinates from the 1919 x 1009 game client, excluding the 23 px title bar.
LaptopButton(asset,w,h,&x,&y) {
    static buttons := Map(
        "train", [960,691, [[1002,923,0xB8382D,22],[1124,924,0xB8382D,22]]],
        "birthBtn", [772,936, [[684,920,0xBE9948,58],[850,920,0xBE9948,58],[1124,924,0xB8382D,24]]],
        "birthModal", [960,700, [[836,677,0xBD9944,60],[1100,720,0xBD9944,60],[1060,276,0x4593DD,25],[1319,276,0xCA352E,25]]],
        "watch", [480,813, [[395,804,0xB04F25,23],[565,826,0xB04F25,23]]])
    if !buttons.Has(asset)
        return false
    button := buttons[asset]
    for sample in button[3] {
        color := PixelGetColor(Round(sample[1]*w/1919),Round(sample[2]*h/1009))
        for shift in [16,8,0] {
            if Abs(((color>>shift)&255)-((sample[3]>>shift)&255)) > sample[4]
                return false
        }
    }
    x := Round(button[1]*w/1919), y := Round(button[2]*h/1009)
    return true
}
LaptopFind(asset,&x,&y) {
    static layout := Map("finished",[1482,755,45,36],"watch",[432,804,96,20],"train",[863,681,240,22],"stop",[1039,927,49,20],"closeAd",[1502,215,22,21],"playing",[1507,755,18,20],"rushOn",[464,804,33,21],"birthBtn",[748,925,81,21],"birthModal",[904,685,112,30],"closeBirth",[1338,273,54,21],"headerBirth",[495,266,113,29])
    if !layout.Has(asset) || !GameRect(&sx,&sy,&w,&h)
        return false
    if LaptopButton(asset,w,h,&x,&y)
        return true
    r := layout[asset], scale := Min(w/1919,h/1009)
    cx := Round((r[1]+r[3]/2)*w/1919), cy := Round((r[2]+r[4]/2)*h/1009)
    l := Max(0,cx-Round(r[3]*scale/2+w*.05)), t := Max(0,cy-Round(r[4]*scale/2+h*.065))
    right := Min(w-1,2*cx-l), bottom := Min(h-1,2*cy-t)
    for factor in [scale,1.0] {
        pw := Max(4,Round(r[3]*factor)), ph := Max(4,Round(r[4]*factor))
        if ImageSearch(&px,&py,l,t,right,bottom,"*32 *w" pw " *h" ph " lap-" asset ".png") {
            x := px+pw//2, y := py+ph//2
            return true
        }
    }
    return false
}
LaptopFinished() {
    if LaptopFind("playing",&x,&y) || !GameRect(&sx,&sy,&w,&h)
        return false
    if LaptopFind("finished",&x,&y)
        return true
    ; Fallback inferred from the PC play icon and the laptop progress bar.
    scale := Min(w/2558,h/1410)
    pw := Max(5,Round(18*scale)), ph := Max(5,Round(19*scale))
    if !ImageSearch(&px,&py,Round(.69*w),Round(.65*h),Round(.89*w),Round(.85*h),
        "*40 *w" pw " *h" ph " playAd.png")
        return false
    ; Require filled progress near the right end in addition to the play triangle.
    for offset in [25,49] {
        bx := px-Round(offset*w/1919), by := py+Round(25*h/1009)
        if !PixelSearch(&fx,&fy,bx-2,by-4,bx+2,by+4,0x909090,23)
            return false
    }
    return true
}
FindPreset(asset, left, top, right, bottom, dx, dy, &x, &y) {
    if device = "Laptop" && LaptopFind(asset,&x,&y)
        return true
    if !GameRect(&sx,&sy,&w,&h)
        return false
    if !ImageSearch(&px,&py,Floor(left*w),Floor(top*h),Floor(right*w),Floor(bottom*h),"*18 " asset ".png")
        return false
    x := px + dx, y := py + dy
    return true
}
AdFinished() {
    if device = "Laptop"
        return LaptopFinished()
    if !GameRect(&sx,&sy,&w,&h)
        return false
    ownPlay := FileExist("endPlay.png") && IniRead("positions.ini","endPlay","x","") != ""
    ownMark := FileExist("endMark.png") && IniRead("positions.ini","endMark","x","") != ""
    if ownPlay && !MatchSaved("endPlay",&px,&py)
        return false
    if ownMark && !MatchSaved("endMark",&mx,&my)
        return false
    if ownPlay && ownMark
        return true
    for scale in [Min(w/2558,h/1410),1.0] {
        if !ownPlay {
            pw := Max(5,Round(18*scale)), ph := Max(5,Round(19*scale))
            if !ImageSearch(&ix,&iy,Floor(.52*w),Floor(.51*h),w-1,h-1,
                "*34 *w" pw " *h" ph " playAd.png")
                continue
            px := ix+pw//2, py := iy+ph//2
        }
        if ownMark
            return true
        dw := Max(4,Round(10*scale)), dh := Max(4,Round(9*scale))
        if ImageSearch(&mx,&my,Max(0,px-Round(85*scale)),py+Round(10*scale),
            Min(w-1,px+dw),Min(h-1,py+Round(40*scale)),"*30 *w" dw " *h" dh " endDot.png")
            return true
    }
    return false
}
Locate(name,&cx,&cy) {
    if (name != "rebirth" || IniRead("positions.ini","rebirth","location","entry") = "entry") && MatchSaved(name,&cx,&cy)
        return true
    switch name {
        case "ad": return FindPreset("watch",0.04,0.62,0.40,0.93,67,13,&cx,&cy) || ScanGame("watch",&cx,&cy,&stage)
        case "rebirth": return FindPreset("birthBtn",0.29,0.86,0.50,0.99,52,11,&cx,&cy)
        case "done": return FindPreset("closeAd",0.65,0.10,0.95,0.38,12,12,&cx,&cy)
    }
    return false
}
MatchSaved(name, &cx, &cy) {
    if device = "Laptop"
        return false
    if !FileExist(name ".png")
        return false
    if !GameRect(&sx,&sy,&w,&h)
        return false
    x := IniRead("positions.ini", name, "x", "")
    if x = "" {
        if name != "train"
            return false
        l := Floor(w * 0.32), t := Floor(h * 0.55)
        r := Floor(w * 0.68), b := Floor(h * 0.78)
    } else {
        y := IniRead("positions.ini", name, "y","")
        if !IsInteger(x) || !IsInteger(y)
            return false
        oldW := IniRead("positions.ini",name,"width",w)
        oldH := IniRead("positions.ini",name,"height",h)
        if IsInteger(oldW) && oldW > 0 && IsInteger(oldH) && oldH > 0 {
            x := Round(x*w/oldW)
            y := Round(y*h/oldH)
        }
        halfW := IniRead("positions.ini",name,"sampleW",44)//2
        halfH := IniRead("positions.ini",name,"sampleH",16)//2
        l := Max(0,x-halfW-33), t := Max(0,y-halfH-19)
        r := Min(w-1,x+halfW+33), b := Min(h-1,y+halfH+19)
    }
    if l >= r || t >= b
        return false
    if x != "" && FileExist(name "-core.png")
        && ImageSearch(&px,&py,l,t,r,b,"*38 " name "-core.png") {
        cx := px + Min(21,halfW), cy := py + Min(9,halfH)
        return true
    }
    if x != "" && IsInteger(oldW) && oldW > 0 && IsInteger(oldH) && oldH > 0 && (w != oldW || h != oldH) {
        scale := Min(w/oldW,h/oldH)
        sw := Max(4,Round(IniRead("positions.ini",name,"sampleW",44)*scale))
        sh := Max(4,Round(IniRead("positions.ini",name,"sampleH",16)*scale))
        left := Max(0,x-sw//2-Round(.035*w)), top := Max(0,y-sh//2-Round(.035*h))
        right := Min(w-1,x+sw//2+Round(.035*w)), bottom := Min(h-1,y+sh//2+Round(.035*h))
        if left < right && top < bottom && ImageSearch(&px,&py,left,top,right,bottom,"*32 *w" sw " *h" sh " " name ".png") {
            cx := px+sw//2, cy := py+sh//2
            return true
        }
    }
    if !ImageSearch(&px,&py,l,t,r,b,"*24 " name ".png")
        return false
    cx := px + (x = "" ? 145 : halfW), cy := py + (x = "" ? 10 : halfH)
    return true
}
ScanGame(stage,&x,&y,&seen) {
    static times := Map()
    mode := stage = "watch" ? "ad" : "rebirth"
    if times.Has(mode) && A_TickCount-times[mode] < (mode = "ad" ? 1500 : 600)
        return false
    times[mode] := A_TickCount
    hwnd := WinActive("ahk_exe RobloxPlayerBeta.exe")
    if !hwnd
        return false
    if !GameRect(&sx,&sy,&w,&h)
        return false
    cmd := '"' A_WorkingDir '\BirthScan.exe" ' stage " " sx " " sy " " w " " h
    result := RunWait(cmd,, "Hide")
    if !result || !running || !modes[mode] || !WinActive("ahk_id " hwnd)
        return false
    seen := (result >> 14) & 3, x := result & 16383, y := result >> 16
    return x > 0 && x < w && y > 0 && y < h
}
TrainingVisible(&x,&y) {
    if device = "Laptop" {
        if LaptopFind("train",&x,&y)
            return true
        if LaptopFind("stop",&x,&y) && GameRect(&sx,&sy,&w,&h) && Abs(x-w*.554)<w*.025 {
            x := Round(w*.5), y := Round(h*.68)
            return true
        }
        return false
    }
    if Locate("train",&x,&y) || FindPreset("trainAgain",0.32,0.55,0.68,0.79,45,10,&x,&y)
        return true
    ; The train prompt can fade. Check the normal, non-maxed STOP button.
    if !GameRect(&sx,&sy,&w,&h)
        return false
    row := Round(h*.948)
    for fraction in [.529,.577] {
        c := PixelGetColor(Round(w*fraction),row)
        if Abs((c>>16)-184)>20 || Abs(((c>>8)&255)-55)>18 || Abs((c&255)-47)>18
            return false
    }
    if !PixelSearch(&px,&py,Round(w*.541),Round(h*.922),Round(w*.57),Round(h*.956),0xFFFFFF,22)
        return false
    x := Round(w*.50), y := Round(h*.69)
    return true
}
PressGame(x,y,mode) {
    global macroButtonDown
    hwnd := WinActive("ahk_exe RobloxPlayerBeta.exe")
    if !running || !modes[mode] || !hwnd
        return false
    Thread "NoTimers", true
    try {
        if mode = "train" {
            if waiting != "" || !running || !modes["train"] || !WinActive(hwnd)
                return false
            SetMouseDelay -1
        }
        MouseMove x,y,0
        if mode = "rebirth" {
            Sleep 35
            if !running || !WinActive("ahk_id " hwnd)
                return false
            SendMode "Event"
            MouseMove 4,1,0,"R"
            Sleep 35
            if !running || !WinActive("ahk_id " hwnd)
                return false
            MouseMove -4,-1,0,"R"
        }
        if mode != "train"
            Sleep 75
        Critical "On"
        if !running || !modes[mode] || !WinActive("ahk_id " hwnd)
            return false
        try {
            macroButtonDown := true
            SendEvent "{LButton down}"
            Critical "Off"
            Sleep mode = "train" ? 25 : 85
        } finally {
            if macroButtonDown {
                SendEvent "{LButton up}"
                macroButtonDown := false
            }
        }
    } finally {
        Critical "Off"
        Thread "NoTimers", false
    }
    return running
}
SavedDialogRebirth(&x,&y) {
    return IniRead("positions.ini","rebirth","location","entry") = "dialog"
        && MatchSaved("rebirth",&x,&y)
}
ReadRebirthStep(&x,&y,&seen) {
    if device = "Laptop" && LaptopFind("birthModal",&x,&y) {
        seen := 2
        return true
    }
    if MatchSaved("confirm",&x,&y) {
        seen := 1
        return true
    }
    if ScanGame("flow",&x,&y,&seen)
        return true
    if SavedDialogRebirth(&x,&y) {
        seen := 2
        return true
    }
    return false
}
TrainPulse() {
    if !running || waiting != "" || !modes["train"] || !WinActive("ahk_exe RobloxPlayerBeta.exe")
        return
    try {
        if TrainingVisible(&x,&y)
            PressGame(x,y,"train")
    } catch Error as problem {
        StopGame()
        status.Text := "Tạm dừng · " problem.Message
    }
}
Monitor() {
    if !running
        return
    try {
        if !GameRect(&sx,&sy,&w,&h) {
            StopGame()
            status.Text := "Tạm dừng · Quay lại Roblox rồi nhấn F1."
            return
        }
        if modes["rebirth"] || modes["ad"]
            Tick()
    } catch Error as problem {
        StopGame()
        status.Text := "Tạm dừng · " problem.Message
    }
}
Tick() {
    global waiting, running, locked
    if InStr(waiting,"birth") {
        if TrainingVisible(&x,&y) {
            waiting := ""
            if locked.Has("rebirth")
                locked.Delete("rebirth")
        } else {
            if A_TickCount - locked["rebirth"] >= 900 && ReadRebirthStep(&x,&y,&seen) {
                if PressGame(x,y,"rebirth") && running && waiting != "" {
                    waiting := seen = 3 ? "birthMenu" : (seen = 2 ? "birthConfirm" : "birthReturn")
                    locked["rebirth"] := A_TickCount
                }
            } else if waiting = "birthReturn" && A_TickCount - locked["rebirth"] > 2400
                && FindPreset("headerBirth",0.18,0.20,0.39,0.39,72,15,&hx,&hy)
                && FindPreset("closeBirth",0.64,0.20,0.82,0.39,33,11,&x,&y) {
                if PressGame(x,y,"rebirth")
                    locked["rebirth"] := A_TickCount
            } else if A_TickCount - locked["rebirth"] > 8000 {
                waiting := ""
                locked.Delete("rebirth")
            }
            return
        }
    }
    adUnavailable := modes["ad"] && (FindPreset("nextAd",0.12,0.70,0.32,0.89,54,10,&x,&y)
        || FindPreset("rushOn",0.12,0.70,0.32,0.89,19,11,&x,&y))
    if waiting = "adReady" || waiting = "ad" || waiting = "closing" {
        ; Allow the player time to open before treating visible HUD as a return.
        if !locked.Has("ad")
            locked["ad"] := A_TickCount
        elapsed := A_TickCount - locked["ad"]
        if elapsed < 1000
            return
        if Locate("done",&x,&y) {
            if (waiting = "closing" || AdFinished()) && PressGame(x,y,"ad") {
                waiting := "closing"
                locked["ad"] := A_TickCount
            }
            return
        }
        if waiting != "closing" && !adUnavailable && Locate("ad",&x,&y) {
            if modes["rebirth"] && Locate("rebirth",&rx,&ry) {
                waiting := ""
                locked.Delete("ad")
            } else {
                if PressGame(x,y,"ad") && running && modes["ad"] && waiting != "" {
                    waiting := "ad", locked["ad"] := A_TickCount
                    status.Text := "Đã bấm WATCH AD · Đang chờ video."
                }
                return
            }
        } else {
            if !adUnavailable && !TrainingVisible(&tx,&ty) && !Locate("rebirth",&x,&y)
                return
            waiting := ""
            locked.Delete("ad")
        }
    }
    if adUnavailable && locked.Has("ad")
        locked.Delete("ad")
    for name in ["rebirth","ad"] {
        if !modes[name]
            continue
        if name = "ad" && adUnavailable
            continue
        if name = "rebirth" {
            if MatchSaved("confirm",&x,&y) || SavedDialogRebirth(&x,&y) {
                waiting := "birthMenu", locked["rebirth"] := A_TickCount - 900
                return
            }
            found := Locate("rebirth",&x,&y)
            if !found
                found := ScanGame("birthBtn",&x,&y,&seen)
        } else
            found := Locate(name,&x,&y)
        if found && running && WinActive("ahk_exe RobloxPlayerBeta.exe") {
            if !locked.Has(name) {
                if name = "ad" {
                    waiting := "adReady", locked["ad"] := A_TickCount
                    status.Text := "Tạm ngừng luyện 1 giây trước khi bấm WATCH AD."
                    return
                }
                waiting := "birthModal"
                if !PressGame(x,y,name) {
                    waiting := ""
                    return
                }
                locked[name] := A_TickCount
                return
            }
        } else if name = "rebirth" && locked.Has(name)
            locked.Delete(name)
    }


}
InstallResources() {
    WriteResource("lap-finished.png","iVBORw0KGgoAAAANSUhEUgAAAC0AAAAkCAIAAACSdyQFAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAADsMAAA7DAcdvqGQAAARFSURBVFhHxZdNSGpbFMfP197nw3MSKmvUKAePSnxhDRo5i4igkZOSIN6owEFggyDCQXhD7byn0gmhD5Cgpo2jSYE0CYLCWYOaFBRCUX523A9atJ95tXeFq/0GctSla+3/Wfu/12GYZsK+wzAMz/OiKCKEqiNaAM/z9BqqYRiG47j/IloDrF4QhLa2NovFAh/Kslwd12zm5uZcLheoghASRfEbxGAY5unp6eDgYGxsDMRACCmK8g16EEJM07y6ugoEAk6nE2Nc2SitgxBSKBSKxWImkzk8PPR4PB0dHfCVqqqapgmCwLKsIAiVHf37yWQypmkSQt7eub29jUQig4ODnZ2dECDLMkKI47jm7udyuZzL5bLZLHknn8/f3NxcXFx4vV6HwyFJEoSxLNvc/oX0xWIxm83m83nTNMvlcqlUSqfTu7u7brcb7MRisQiCUP3j3wjUQSmXy6Zpvr29EUJOTk48Ho/FYsEYq6ra3P4ol8uFQqFUKlFhisUiIWRvb292dra3t1dRFNg+zb0vz8/PUMHr6yvclFQqtby87HQ6wVEEQeA4jmXZ5vYpIYSKcX9/n0wmx8fH29raQABQAiGEMW6uqby8vEBbnJ2d+Xy+np6eb/Ox6+trwzBGR0e7u7s1TaN7taUcHR35/X673Q5vwSea25I1cbvdNpsN+lHTNKjgG+qArPwHsDuqI1oAHGNwkiGEeJ7nOK651lkTOmqoqmq1WqECURSr41qALMuKosC1KIqyLNe9NfAFz/MgIHyoKAp4vqZpsAJwm4bA7zAM097eDnWAidUGWgkMThRFSC9JElgvbDY68TYEVM8wDPwVxpgurzZUK1g0VGa1WqlCdKRrCFgPXcZXFUAR0NgIoUq/kySJ53mY5ECq6jz/B5UQ3sKS6vo6BHEchzGGwjHGNptN0zToDzr4f0ryC3R1ddHEPM9LksSybF1rn5mZ8Xq9f32wuLiYTCaPj4/39/eXlpbm5+f9fr/P56MBv87ExETlDAwXdf1D1/VwOLyxsbG+vm4Yxvn5eS6XI4TkcrnLy8sfP37EYrHNzc3V1dV4gwQCAUmSaCkgUnV6SiQSCYfDhmGsra0lEomHhwdCCB1hwuFwKBTa2tqKRqN/N0g8HocU0OYY469GUV3XY7FYPB5fWVlJJBJ3d3f5fB6KSKfTOzs7wWAwFArpuv5PgxiGoaoquBF9rStJLBaD2oPBYDwePz09zWazhULh8fExlUptb2/ruh6NRuHG1aQ6/wcLCwtgoFAB+GHdOvr7++12e19f3x/vDA0NTU1NTU9PT05OjoyMOByOgYEBp9Ppcrn+rIOjDsPDw+AL8LAEO4U++FcDQRhjeLqCbqIzoyAIsiyLolh3v9X3WZCBnhugx1fW/rNWUBw0F3QZOFtNPpnGZxBCtDGpkXzKRIGjBGMMAkqSBDM0+CAdrL+ATjpV0IOiMvLTLyv4F3TbFgq7PzMEAAAAAElFTkSuQmCC")
    WriteResource("lap-watch.png",
        "iVBORw0KGgoAAAANSUhEUgAAAGAAAAAUCAIAAAD9Sa+4AAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAADsMAAA7DAcdvqGQAABWwSURBVFhHJZhnUBtmmoD5eztzd7u3NyleG2NACDUkeu9VvVeqa7Jpm3XsbHIpm8SxndheG2ywKEJIQl1IQoCoBhtwo5gOoogiBEIgCdE7fDfczTx/vn/vPN+P95nXo5Hk10L2b2Mgawk+yqQzsqQPFame1SRoCzdIg/U2kKCtbHQTFd5KRzyjwFSx7yviPBupQR3c6LcXk56zIp5zIhvJgUYSug4f0EQNec6KbOfGvMyMa+fGNJKD1KnQajJSR4HrqYgaGrKOhjLSEPV0ZD0d3sRCNzBOn7VUZA0NaaCjDHRULR1VS4E20PzbOJhmJsJI9KsjQ4xEv2dMZBMV3s4LrCdBa/DercyAJhpMn+7VQIEaCF5VuHNV2PPVRF8DEaYj"
        . "wjVkuIaOFuL8dFlh2sxgNRNp5GLq6LB6sl93XlgLy7+B6V/HhBkYMBXFT06EqKmwOg5alHxGkXa2Gn+hkeTbTPFvJECMGRf0qZ4eTSxUHRWuzrigJUJrGJhadpCBHaKkIMVYiCTDR0mAytIviBLOKFI9tTgfeZKngYJREwPK47x01CBxkp8Kj5YkQ3WUkBp6uDQNLoyDVKYiVFiMAotWYTEaSrCcgpbTAuS0ACUNraFhtPT/J0CG95fh/SuxfhVpvoI0n3IsREyEySkoFRmuJkFlWF8lAaIlIzRkfy0ZocD6GNnBKjykJPr90pj3qsnIehZGlQGRJJ0xUPw0uPManFcNBWakY7RklJyIkFKQ5WSEmBkopCPLSVApwVea7ilL+lCTcV5H9dfQ4AoaQkZFiv+PSnqAgompJMHkBKgG76PF+xrwPnUESDMF1kJHeiiwPmoSTJhyQUyASkjwMryfghsqYmDEdLSSFyamBpRjIQoaSscIrGag"
        . "67MitZxIIRFdEOdVSQtRMiL0OYlSSoiEGqJhR4vIQRX4QCk9Qs2KkTOjlIwoNS9exAwTsU8Rs8IkrDAZK/QUdrAmM0rFi1RwwivZoWJWmJgTLuFGVPIiy8kIJSdYTA1QsINkzCARCVbFDVexg1SsEBkVVcUJ03JDxXi4hABTM4KVFGQdB60nQ3QkvzpGQC0tUImHi/FwMS1QlRtTQkeX0VFSbpCKja7LDG7mBVUR/BQ0VAUZzsdCnmD9yhnB8tx4WVaMgBoopgVKaSgVFaWjIWrpqBoKTI+HajIueEjJcG12RCUzUHclXnM1UcAJFeXF5lMDCqgBFbnRhRQUn4rSX00QUpD/iv1AlRleRAoo5UQoLiU/oQYKuVHFrDBxVnwhNeQJKVCYGVeZk1jMjOBTw8s4sRXceD4rqpAd9YQT8YQTUcgJe8IOLWKFPmWGPmUFF9GDCyiYRxR0ATOYz4suzo59zA6/T8GUcMNEOdH5JGR5ZoT0UkJF"
        . "ZoTmWqqQF56Ph/+W5CXNjq3+JINPChDQg7RXUkS0AB0rQEuB6ChwAx2tIaFE6VAZLUR/JaWCG/4ABxXlRqqvxhWle4kJkJbscDUJJiAiZTlxqiupFTkJgqwE4cWUEm7sfRxSxI0U0NBleL9KEkzPxBi5QdW0ADXO10NFhSk4gWJm8FjhddBXDcYajt4ouwpv8i8lO5tKgbUDDNVMiH4pZIZVXkoBfQYw2gxGWk5eKIrZ0U/o4aKr6Tsv5MDcCcbbwXDTqOQuPzclnxb59t5XoMsA5nuA+SWYfgmmOsBk+ymmF2D0ORhtzWfFPclOFP2d2V70je25BEw0g9lnYLLxuF83byio+/nKsOgWGDCA8SbwVjvw5GvxpfgHJNiLW9fAGzUYNoKR+mXt/WJaQCUJqsR760j+eipKgYOVZ8BUOYltP1wEUy/AQA1YfHPyRqm5lspP9zVywmR4v5orcXOi78Fw/enMo63A1AZMz8CgcadTPir6WXOd"
        . "UcwKE1KQKgZaT0XoCBAPPemCinBBwQh5e+czsNAD7INgtre3/H7+ZZLjjQG4x4BzBEx13csiyP9xGdiGgduyPzs0K35cwUh8yoiq+f4SWBg4mu0Hy1PAPbM91i76KiufGl9z8zKYfQcck8cr5pNVy75tHCybwfI8sM6B6am9rs7f6en1d/+xOfQcOE17LpN9uh3sDgHXS7DSA+x9tfnfm2oqwHzv0Vg7mHrXee/rQiZScjlC9RUXTL89Nb42ZKt/XMQIUNBQapxvFQ5ioCJ0VHQlBVPCiTnortub6gJrFrBiBs7J5/dvChjRLXmJsozzYvK5eeX/gNX+7bVJsLd47BwHi71g/i1wDIOd2W1rv/be1wWM8CpeaCMT2USGeBgp3qqMcxpGRO31rJOZLrBsAsuT5nrVd2zs/vzA9pp5a31m3zL64JM8Y+Ft4Jw92FzeW5xp++lmBS2plJc4pvgXWDYdOmbcy9ObTjNwmZS/fPoAH/nixy/A"
        . "zLtDy9Da/ATYX9tcmtq1zexbZtcGBsHEFBjoK/041/ZMB1wzB67pk91FsDMN1nu2x6vBcjdYHmop/b1bXbZr7gK2UbBgbn/8Sz4bWZSFLv8yc3+i92BxCGxOrLQKBFlhaiammgTT4X0NVEQVDV1OC6q6wT0wdYLNhe3VhYXpYbBlX2rVPmbESslBSgJEzvScVdw4dg9t7toO9pYdUz37o89PBa2Pg8OlzfX5oec6/sVUBRNjJEF08f/tYWTApGlealaUIDPd3dsEnFPAvbBp6r3zaR44cNgWB1ddE4fLU5qCX8ee6YFj+sRlBdYJ8UWmgJ4k/ZRyNNwAlkfBhmV7w+JcGgHr4863OkkeroKd+DQr7QdaPP/bL5wTPYd2E1g1W9uNxZ9dfprLeUDP6BHcOzB1Hi0OA/fM0dyQpUXZX/ztaPk3U7pHC83izqe3hjSlJ9YhsLdyODdhLLx9ixl4LytC8vOXh/NTYHcFuM3zxuLf0311LIyR"
        . "jtQRIFoqXMHElLBD+ypuAdvAxuLo/rptZ9UKNhaBubfqm0vyrEQVN6Scen6s/EuwPAi27EeW8bfCx20/f9Gd/83maMvxqmlvfQa4xqu/y1KyAp/R4LVJH3gYmSg5AaZgRT+hxY3phcBtAU4rWLU1qsXgZH12bsCxMn7otoy9rHdN9x2sTB0vTe4Pvy7JJPBZKW2PbgJ7755tYNMx/vaNcdVpsps7gKO/9iuenJdUgA98QIvJ/ysP2MaB2wTWx6xNlXfI0QW0xHxm8k6fESz37S4OAqe5T8KvvMopSIFLWGEPyJjHWQmCq9Susvungo7cu8tzY53GmVahqa54uEW/szS/47LtWEfd7WohO1zLRBsZcA3WW06AiliBgivJK280YG1i0zoy1tvhsk7sLk0eWQa6Kx7kM2IeEwNK2chxyffAMQW218DkRNut74TUeCEnfkD5aN/et7NqAnuz70q/k7OCGymIZpyvRzUDXcUKraRH8JnxrY/+"
        . "CVyW9fmp4501q3VqbWPJtTq3sT67uza3tjTusE/suefA8tR0jYSfS3mSQ1ho14DVMffCwNhg242bl49Olve3zcA13HH7y3JyhIQW/oQYUnnjClgadZvbDq3tK62i4qwkaR62JC918bXieLUf7MztWYYrPrkiouO1tNjKDFQ5PewBHs1nJfUL7u/PDu04591O696a9WDh3YGlZ8Nq3llbc9qXVqfH1l/oy+lhairMQPFRZngJcRBBVoTmp5wj6yuwOQE2rPn/vNmkEe3Zp8DO4s7kq0eXiPyL6QWZ4YPS28A6BewrYGyy//e7WnaanJdUfefzE9fw/ubEiXtowcgX0oOl8RcMKT4eGiqyJiu6ghIk4MYrblwG1jHnrGlza9W14Vxase5tLbuXJrdc05uu2cWlyaOtJbA20/iv7wvyqMIbV06WR042Z9ftpjfthuxMQl//c/vS8P7SIOhtEnGSVJxYCSe+4otcsGQ6cPSB7ZHN7qqSvOQi"
        . "RsQveNR8t3xt6fXRzsyJfVL82TU+LkVNTVRSIhSZiaXs2IrMtBlVCVgyu+0zq2uL25u2XdsQWJk4XHOCE7Dm3lqdNS83qh+mwJRkiJZwXo71KsVBhB+ndClvg43hw/XxpbHXd65/VCcqso91O2beAfeM8u7Xv2am3+bG9MgeHlimwfwSGJ7s/v2uiJpQSAqV/vjR/vLA7ub4lq1ruVVUwYsVxkGq0+EeahKsOjNMRDz9OuFF0v5Q58ai2b3hsLvt7g3H/Oi73hbDrmN63THtcM3trVnByljp37PvXaY1C/NPNuYPtxcP3VZz/+vjzZW99aXtHfv28gSwmbRfZhekIiqzUwRf5B5bR3bXxnZX+0eMJbdZUU95CcVXM1aGDbvr/Qc702Db1iMqKc1hPcRGSbOxDwlhkovEMl7GuPQpWJnb37AfnaybJ3vA6vTu3NDi+NDe1qZjxb2xYN18WafMSVRToRrcOTXBr5QEl39Nc47UgN3x7dWR"
        . "46WJ7Yk+YJsCrtn1xVGwb5992/xtFuHuZXx/teDE7QRrO2DW1vbwQQEn5QEvvq3y4cbS8Maaad8xMKh8IMxKkhJCjPQIDzXRV88KEBGgxQS4kBO/2akHzpkNt23ZaQWH28+VIunvPwLnzL5r9mDHsWEbB9MvH17B3/sra6KjZss+ue+2go0lsDRzsjjnnBgC++4tu/nI3G+rFRVSw4tZMeWf5+6Z+8DWDNidmXyhengR94gZe58ZaeTfPHL2nGxMHi2PH4/325v0L4tuvyu9Oyl7svdC//bRj+Yq4e7s6KZjbndrsVb59MdLxDtXGWV3f3Rapve3d4BreaVJWURAVtFhVXhPLRUpoKG1P+WC1T6wN7XtGDqc6QOO2Z2R7tO82LevLYzsLoz9co1zKxf7VlW0tTi363Btz87XFj7iX+co737snu46Wp89XJsEWxONdz4vo0fJKeEGWoiHnuRTx0bKSBekNHj1xWRT2S2wNHrgmt53Lx45"
        . "LLKfvnn8Sd7ORA9wzR67F8CaxfFG8ehKEv9mFlgZAXu2PcswsM8sNer2el7ZO1uAa2F3cQIsTRwPtMg/IT1mRkr+lgPmR1yTXUeOCcvLmjvctKec5EfkMMnfaNP1JcA5DBxjh+ZuMD8AVkaBbRDYxoC53/DL9VFNOVgyHztmwapZ+Ovnv2Ul32LG8b/+CLgWt2zWPcvE+nNlJS9cx0RocOel6RAZN3K9U7Iz3XbkHAJu085g+1yNbLvr2dZAB9iaA1uWE/tUu/jxXW7SoKIAOOaONlfXbXOHDjNwde/Mt67P9YJNK9i1rHQo665zpJQwPTW0mhzgUY0/38JF6hkQOdlXRPB/8V3O0UADWBk9to5sDL3Kz6E/YOEsDQpgHQJWE5jvtxoL8vMiTNUFwNEPFnrB1Ou+ol+N1y8JeAThNa65XgUsQ8A1BSY6Wn+9lk8JEV8hg+EOYBkG65aVzrrHuSQRN1nCjJawYrrvfrbdKj0t2uV+sDYO"
        . "nMNbc29dAy/ARG+3+JGlRbkz1rU62A4sve/Ev5XnJRdxYgSf8sDsMFixApvJVc8vpyGaskN0BIiOim79ggzGGoCrDzgHtsZf8D9mFWYRKz7haX/6fMfUAdYmwbLJ/lzziB45WPzD4WTXsWN6d9l8sjEJdrqBqwNsTwProL1F2vrTlUpyqCLVX49HVKV6e8hj/1iD9zTQvA1cRDUnqPeHLPBWDRa7wHzP/uvaUk5GET256/GPhz0NYOI1sLx59jO3ODvwuEcO5l+AkTrQZ6i+msFP9BdmoCWsuEnhHTDZeVq6vdXm8u8rc2K7/nkFvK4Goy/B6GuztKiMkyohBKszUNI4iAYb0HANO1TwlbOl9NBkBItvwMogWByca1FJvr38WvDraTQ7x8BQc+cv11SZ4TWXkxpuXASDnWBuFAy1TZbeEJC8VETfivgP9RTMm685oFcL5tvBXPv6K/VvpIinzEQ+K0F0jbL9RnuagtOvwUjTm2+465Jb"
        . "YKABzHYfzXWf2F6ClTqwYLA2iUyS/OYbvEoCpirZrwUHb8L6GlLOebTRYY1kb0XGGRnxfHnKGX6yp4gd8oSO+S0dxmdE3YuDCiiRqo/Iqs/pT3kJd9P8VbkRpVT/sszQAibmERUpz4nQswOrCH5GJlpOgBVhYWXcyCeM0KfMcO1HqUIKsiD2L0pmuDwXq7xKk18iStmxLbyodzkJb2lhTelIRZqfkIQq4Ybm50Tez0u4fyntB2rEb7yE37jRDzKj7zJC7xAxZfQoJTPcyA2q5YbkJyEFXOxjdnpZdooqL9SQg2zJCdaR/A30QBUzuPqTjPJLCYU5MT9j/QWsGFlmQgU98m4SpDQ77iEr9AEZU4CHlcR+IMdCK7kx/Jzke5nxdzPDfs/1eZTnX5KXpLxIlFGCpQmezen+r4iINhykiQDxeEFHNpL8tESfumxMQ15oDS9InxUkIUP1meE6XkQVM1JERJfTgvlUtCo3RsEOKU25oOeGFaX7"
        . "iNlBiqwQIdHLwIIKYv4givt3A/WCGHdOwUTJ2MElOJiCFiwjwDuuxjRkhkjpoXxcgIAYoCSjajIutOF82tJ82zLgRhK6ioaRsjASblgFL1rAjVFcTeazA/OZqCJ2gOhihPpinJIaVoVDqVM/bOFhqjlJNXkMORdbQQsT48/qGeeVGZ7ixL+o8FApDiKiIEopMFl2uJQXKiShKghw48V4Q25UJRMtZgU0/jXBmBdupCMNZKScHCimhpVSQososKeM98u5ZwuxMDkjRkWAKxI/rE3yakz2NqZ4t1CQHsZ07zosRE3wU9Lhcqq/nOxrYPjX0f3V6Z6y5LN1rCANHa3JCi0nQeQ0v7L4D5rYUc28RBEWISRAT13QfXTsCzXMM7L0P9SzzuooZ1UELw0VKSfAdeTg51mxVXhPFdFTTPQ/vTQxkDVMeD3+3Cua32sa6hU7rJkdXkUOkOJhChJSTQiSpSM0NH85w1eRjRRzoUKal4Toq0lFNhED"
        . "DWkf1BG9tYRIFTFJSY6togap0t8zkN6vo/tridAqsp+a6KskQ6REbyXFX0nxP13N6efrecGNWcHC5PfKE/9LSz5bEvlvzVx0LTVARw420KPqmPEGRpCO+6E+85yaFaJjx2ipcFXGOX26b3U6VIeDG0gBHq0UdCstSMcIktMCxGSonOxbS/VuInl1sPyNOM8aKlRD81cy/NUsaC3TW0/wVsXBVUnBVcRwGQmj5QVVZSEEhD+JyP+hov5JTfrP1ixIIwtqIEFrSRhNIkKfDlekv69je0tZ/hU0vyoeXEv11KT9sYl8rhrnrSUgFCRMJQGjIaHryIHNuJCmNFhDxplm+of1md5VbE8Z+T0V7mwjDt1BCX3BgBgJ52tJMYrUGFVqaCM16Bnl/HPGWT3BW0uBaok+BppfEwfRxIbX0SBGBlRH9qkinq+lQZo5sGaGTwv9bDP1fQPhvRoWSklGq7CBBlx4CyG6GY8ykv6sJ/9ZxwyWU0OUTISa"
        . "jahiYLSsCDUrSkoO+l/dAsPZ4CWCwwAAAABJRU5ErkJggg=="
    )
    WriteResource("lap-train.png",
        "iVBORw0KGgoAAAANSUhEUgAAAPAAAAAWCAIAAABxKoZaAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAADsMAAA7DAcdvqGQAADhuSURBVGhDJXsHdFTV9v5Ops/c3vu90ycdEjoCNlQUEURBOoQgJfTeO4gU6agotqc+6+/ZXlWUTtpkMskkoddQQnoPzfzX+J/1rVlrZp05Z889++xzzre/DSzNUTZWZ/waG8BdIoowHC9SPG2222TZS9Oq4Q6YrRaGxXHa4kCB0zGXStpo0mXBM/TkVF5TnHaZtVFsohkHJ4tjrGyx0Ryja6rXZErgJZoXaJJCKRJnKNrlpBISUJuDE5QgIchOisEoGSdYTeZkyqHiiF/iGMGp+HhZFSRBTPb5cKvDJ3kMSdNFUWQZQw0InFvkFU1RJY7lWJoRRIqXKIEjOYpmcIpEKNxJ4U6ScPkCbhvpwETayZIuhrYjqKhJtEY42ARWtUq6"
        . "C8OsPEl6RIVHCJUSPAIvsw5dxRSFwgiX6jY0nyEHVdHHKQqhC5hboD2SoKq6pHs4zcBZkiDsIusMqEyyV/YZqqIomqIzDEOzDK8InEAjuBmnQVZtdit4NYklUI5kNdkjyYbFYZd1jaQ4VZVp3k6yVlmVFNlNE7LIK5KEGR6eEzVe9tGK7GJwVuYFTXKRuOKWvB5C5BM9CuLWRJZ1Wx2Sg5BwWrFbSYeFEQi/LQF3exQHksDErRFpRvgLIkOLLCXylIBZrN1CAZ+sOUw2t+LFMY5iNQch4ILqZDgHjvMiR5EI7nJ6jRTUKdsRgeA8lORHGY1kZFnyaEJAoDSaZhHULvGYIeI8YVV4UhJ5kuJoTsVpBcHjHmW1JcoqJUioHQEH7bTTqJ3G7RRpJzk7Rce/YewuBgeHHWUkgnebHLzqS01wJZIqaSFJF6Pa7BKJ6SSpWh2YnSQcFI7TFCtxJnuCi3BwMkuSpESIwNIcjyscphKIhKEsTfGS"
        . "IsuqwAksTrCJCQ6WESmKUHWGE5y0YPalSS4VpzSJcvJeTDfMhAfBNMHuIoBQEUrnKF7FMImjFUN2EwSmuxWSIzAaxQiUYThZMhTJT9KGzcVZMdJJ8gihsKzq1lhDcHlohHEmUIzVE5IcTotHU3GbJdnQDY53JZp4CnNaTTjCIi4aRwkKc/EUInIkw7EUx9MsQdEuhnSymJV1ORin3ZYIssLREk1rAiowpBSfVEXVPUEDZcwuAkTFFfBqKf5gUHNLOBtS/W5eoFFQRLvPw2mq4PW6JV3mvCKrM4qAGyzu42ifJOuaV3H7Wd2Q3brXEN0CLmNWxmEiXHYcxVRRkgRRFHlRFgRVFBWSE80UA16doV12haFYBNUlg+dkX8DLiLRhePx+Lyc5KM4iSLym+hXOEzB8HGPheAfP64qRKnk9rCbSIu/CMVpkFZ3zubGAjmQEeJ8iCpyP4UNWlKUFhWNVgTI0NoRZaVkmKcZKEBhBUBgRnwIMJ3Gc"
        . "JHGGxiiBJjwST6FOp9WmKW6S4hlewTjBxTIIx4qqpiiKKgoyJzGojiNumvW4KMVBSC5KoBiaImgeUXhcI0maZjCWtIqkmUcTNBbRRA7HSZzibU7SjuCSIlqsYLOBwwkYZUIFJyJgCI8jPI1wAsLxKI8ggpNWeEKQCV6nRb/ZJrCiD0xgIRIRkXKxvNVCOywMSQiipHGKZEXsKI5wIoVQVoJzkjyKIE4ZF4FmGVHXGVVhVIlTOVIgEMqOEjaSQg1NJ3FKEnlRoFnWhZNWmzPB4jQRCiW7dZXU/bjPsEkBVpcF2kVarFR8kaEIyRM86yRkimVwmmH5BJfTRtNOirU5cZcTZ2lBYBWGFBwOEidVs4VHcIETnJyQmBwUOMomyajTCV5NcJkhSZMIK/RM8/CkSeJcNGGTJUGWBLcmulUqLcC4ZZdXEzyq6NMor4L4RZefRwIM5WOY7gFP0JAUhdENQTdkVVYYlKHspMFoybo3oEgqTaoUpzKi"
        . "wQtBtzegBzyKpglIkpfOCErdg3J3P5/s41SPomiqwbE+hgmybFAUdU2JR1aellXBrwl+gfIyeECkQ4aaEvDwOOKR+JDfcHtUhmMRzIViVoqyMxiGmm3xxeayShQh0IQmMxTlFBhSkTmas7Cik+MYQ9YVmjN4yqc6Jd4q8YYkBjlelBQ+Pq4kkBSKYVaRthkckqqLrMuJIzQnagiFITQSf9lQHpc4nGMplyhjosQIcjw68iLCC4QgMvE5lViSQlDMStCIpPCaoTMcy0u0pFKql6VYhCI5SyKKO3iFDVpBoDG/W0siSRpBnBxLKBLGU4iMix7Bi2GErPAUaiNswLoSVQpxCzSDI6oiMUx8z/R4JEHARN4lcE5FIRAi0UmYnYTViTucGO7EUASPf7TZERwX7XaKYQzUJepqiGEYwyuxKobSFoZANZaTWZanifgTwB0UbmdIO0mZGcHB8AhOODmUApKjMImwsXYTnmAlgRSsgmznuUQKBYk2"
        . "yYxZZe08nkghoIqY3yOKIu5AgMASZYT2oJobcxuMQZA0KbF2yklzuEi4QiKjOK0BnlEZnuNFXOIwmSE4jqZJgXEpjINDEtFEcPOCLuiIlSJxyu11KQb07Kl6Ddyv00k6mxmQeibJ6W4y1Y2m+h1JfnsoSLs9TCCkejxCyCf6dbxvJmfwkGJgKRqWptnSVVM3GTLExAzBmcZhvX1agCd8EpGZrGYm60makKqofXxpipns707t7famCEzPgLdXStCvMZpEyjzn1bVUv5wR4P2CPV2xp3DQ3bCG3KRPpgI0EsQtIcLso8wKa+FYk8dLeg3cw9h0B7gdECBMMgaEGbysXaOsMmOWeYTnGIbhBIHzuHVXoi1JN3TaFpAdOm1J0UkOBZ+CC6TDkFlZxr1+SRS4kNfQGLuIQq8UV0iz6PEzh66IhCY7vTKhc2jAI+oylaIJqRLXJ2hIqIVBTQzncAdFkne5EBvmdCmc5BbEeNTk7SSeSOHAEEDj"
        . "wKDAYEDhQOKAk2YHblI8jCckcTxOUmaBBpGNt+ToRF1WvGqKwgbdYjrpcGtsgMdwHjcrdKJXNgdU0AVQCbtE4BTmUiXWK9EKbvXRDj9tC/JOCQWRAA4H1AqYAyQ6waeiMmkh7aByZpUzqZxVZZ0qgyqsS+HNCmfXWE5jFAHDVZoiLRbWacfNwGIgSUBTIBMgOEFCzRqLsJiZJy0ClohaAUeBYoCTXIrKChQDJIebSRBCmD+DV9xOjgVNgCQd0gwIihBgwU1CkIMUySq5QMaAtEFQh3SvpbdfJiCBNGM0ISIMz+iy2WUSOEeSYE7nQDFBhuhCABw2OyW5EBYo2qLxZj8PfhqCNKSLoDshicOTRFEmbVkZDlEAtwYyA0He7iUSuyu2VBm6G4lpbvDrEPBDjx6CINsF2enx0kEfSznhiSwkKwC9AuY+PtMTHhjghifdMMiAATr006w9JHRgSM1U8F4+IkM2BUjIUrCnA55eNP9iIPS0W8jk"
        . "7JmqM1lJ1EQIBpyqSnoNMaCzHs6uozA4hXjKBy+mJQxMtjzhtwxUYaAEAxXop0F3A5KM+IQlK9BHg74c9GNhgALdRXCj0E0AHwGcHSgnqBzm1TWJ4x1mO252kqb4Uw1JoGGQZcCAVEzDQMGtGkvgLjuNY2aAdJ/UJ8XVwwu9ApDpBQUzhWSqZyoa1CBJhJAAMp5AW8GLoSECeb67N0O3+FVgWWCEBAcKDEPpsqKxHGEDkQKRBB9vDfLxH6aIkCpAMg8BEdwSBAOUEwWUggQLEC5Idpt7eCFNBj8HHh5wi0llDZsZd9ookZF9isTaISRCpgZBFtwUeHlwM8A4QGOtLoAsL+fBIYWCoAuyOOjOQDoH3aS/GpOQJIAHA8UCfgT8KPixv97/ghf7CyiEcDsD0ENy9PPYuwvxrpIJCFLglyBoxA3jE0FxQoA1CXZId2Ppms3PQ7rPIbJgsQNJWynMBTSHk2ICpwLLgUBB3xT70ql9fz4yu+Lo"
        . "5qtnNt0p2Xk9b8+Jb1bvXDy8pwIrsp+8VvjJtfDBqpIjRf8+PCBNc4scJ8mkKlsol2JQc94cWv77wfaKv9868170X+8NzAiJFCLwoKvwdB92/dznjn45/+KJjZf/WBf795qrJ977Yvvs3FcHJvPwxXtTL0YP1Fz68XbZz8e/3JuGQZYIk17Qaiu/unf5y9aG76PRg/sPzh08pJvmxrw+Jj0kJOuOz9+be6X4g5vhD24XHqrO31Obt70+f1N9/pZ7Bbvv5n9w6+y3ed8desqPppDwUoZt88yBv7y34OzXb9068eXN3/9W+sOuX96dt3Xe4KH90SQ3hHzg99CGKvhUvleyljvqqfJfD1Wd2lEf3l4b2VVd8Hbt6Y2Npzc05m+uD2+rKtlxJbJzZW7yjx9OuHNqe2v+vpYzuzuKD3VWftpW+em9wg8vnzj43buzJw5P80tWjjCrHOEWucygv5tBnPnnW7fKDlbHDlYc3Xz9zPtDsxjFBRrp"
        . "wK02hROSdPXQ9sXlp/bcLNlRU7nv/97PHpSKzZ/0zLWyj+ouf1x5fMsP783oblg1Jzzpcy8eNbTi1yO3oh/fu/7JxfMf9erN8pKDJBAifpQwpXn5oz8fbr554nr4m1vhT+8W76+N7Kot3nO3eO/N6N5LpUfGjxqoyhjLJygybFw2JvbHgbrS3dXFG6qKt/z90OQefsoj8BzJMxRLoQ4GgWGDmB3Lnjj9zfTzfyy+Wrjkasm6M7+u+fKDOW++0b9fMln0nyNV4e+7bh1tjX3RWHjo7vGt9/K21RTvrCs/eDf2/qUzB77eO+3H/fOqz35WV/R+Q9GhhsL36wo/qCv8oLbo/drwuzVFH325eeaSkX3O/eftu3m7Gop31BbsaIl8XBf+qL3qywuF249+nrt+Wq9hPWgeIIWFU//Ydy3vy/MnPyw7/dnqpaO8fpwVnQyNA8+ghpQok9AnAOtnDor8sLE5+lFj4YFbx1a2RJfXRxbfLVzVEN1R"
        . "F9437Vl867RuN09trg6vbK7cduXsXi8LiAtMGGAGk0ibcBIW5PSrL9nzIPZ2c3jrvaJDKaKFc0C6CjuWPXEnvK+r6m/t5Zsbiha2ly3589KmpsiWhpI9l4++84wf/m//sKsn1lad3NNa/Pcr/37vBQ9MGoDmfbug/Niaqood52Mb8ws3PjdEElSgOVMwJHVL0oOK8x8fr70V/bg2dqih7O320tWd0YX3S+fcL1vYGlvXWLarrvRI6b+3ZzHw5vPkfw+PvZO/obliZ0P5tqbYtpri9Y1lb3Vc3NtUsTv/lwWrctNSjHho9EuGTHAeFh//UvdrBe9VF6+ricxuLc9ti07tCE+6H578sHRmR/mi+soVdypWzx2b8ON7A5sL5z8uWdR8cmbzmXmNhStrC9de+W1xfXh7y/mPIr++vXrukG5+h0hBsu5Ilpwjn9Qv5K2/U7qs5eKqhuiqrqsf7184uJcOPXyMjOMySemU46M9c+7E3mq6sLKq"
        . "cMHJryf188CsUb6r4Q2X8+c3Vay7f3H/yuxeGSykuRJmv5B569Q7tWWbqi+tvhBbO6C/U5ISWdalSTxuMfEOiJ74orbym/rowebo5tbootbS6a2l05vKZ9Wdm3fr3NsLZryksChNJBgi/PjR0obowfbipS3h7IbYpKNfv9A7CJQNNJnzeTWagFee06O/r7gXXdJ5fl5j6eTqkjHVldNvnlt7rvjtkz9tHpRmqSr95HL+zuZz79w9u7QtvPTPsmWtRXNaSha2XVrXdHHLjfDaj7Y++e3bQ1vC77QWr2kvXtoeXtVavKolsqK55C8Ub/zv3gnje0Jz8cqW0tz28pyGgskdxWvr8zbcLdp0u2hj+7l9DUX7fj+yeIAG3Wjouv1H1elD18/svRH+ZMnswRgGDhRcqB0EGpcd0EdP2JiTefG/K7ou7W8Nb6w9tqEjsr02b3Fb+fr66JaqM+urz741Kgu2TpHbo+ubi+e0xZY1xPamqCDJAE5w"
        . "6oRTtFIkLHsz80Hllpa8mc0FuQ8v7kvlIVWEr3e+WHV8TteVXS3hlTUnc+/HVtyvWH3jxJyrfyxsrzzQXv5xFgn/2vfsg9iGphOrW09tPv3+Gy+64fgHrz24sPvRjYM3o1ui+WtHvc4GkxJUt90XED0eySczySr623c7rhV+eCeyt6Z4bUt4Vkd4Qmd4fEdxTkNkeW3JWxdPvnXp+Pbh3eC390d3Xd7fULTy4rFpdRVLL559807J/MZzy++E5zaWLu+6vfvMj5PHPo9maEiG4U3R/CFVHDs0syr2ae2FbW1XlrZVTuqIvtYefqW9aGRbZHJz6bw7pSuulaxaMQ3/14eDGvKmPIxkPyzK7iqb3xlbXVewoqti643fcqsLlj+q+vDUD2tGPW/4eOiTZE9X4Z+fZjeeX3G3eFJdcfajc8vuHZ9XfXJjLxkGJuMpCpusy0mK69sPZtRULr4bGVNT+Gbslyn9VFg2yfvw9q6qwpyGohktJYtv"
        . "F6yf/iI1kIcVryS1lbxdH1lYFZ1xvnjxk30cJAIuB/jdgs4iGgq3Y19eOb2psWRNfMqKsluLxjWHxzVEJt+LTa+KbZ3y+iDaYQ/q1OB+0s3wgceXdjSeGXs/PLwx/FLL+dz1s9IDAuAOQF2g8nD26M575Zubyxd0lk5tKxnXUDKuNjbj3rnNNZc+KDm2WyPgetln5/N3NV3cfTt/Tks4+8+yye3hcS3RaXWxZdcjq26WbP7uwNCf9g2pObOktWhOa9GsuLsXzWsKz24snt0YntdQtPL0R9Ne8sLD88ubom+0lg2vLxj+qGxFZ/HGmrOrGiPrH5Rv6SjZ1Vr86bpxvfuLcPXo7tbS/TVFO6pL3lueO4j96xjtIhCQcNpvw19PVyt/md8Rm11z9pWui7NrT6xsKTpY9tOavO9W5/+4paroo7Zzn+Q8B0tHJdwvX/IgOuN+6aJ7hdt6+UASwcmaKZ9gY0whryX3daWjZEHTyZGt+WM6Y6u7"
        . "yTC8L/rnhZUNp0Y8LJ7+uHRpc+HaK7+uOv/frSf+vvzCqf23Ih/VRj97QoH/HHiivXDag1OTO068Efki4/d3PTVnJnbd2FYf3fLgxufZI/x+BTw6ZuiSphmaogc1tncK+/IAecpQfcoQcd1k9WHZguZTrzWdfK3r/KpduSlThwhTX9ZG9DavHa92XT7UUrTh7smFHZe21J5bFzk5p/Ts3JuRpfWxJV1XV9YXT2+Kzf3krd4ZIqSpRJKmJBlyn27y8CH6+NfoicPh90/7tpZMrD01sqVo6qX/TRn3JEwYKkx+1TukD/zvs7H38qZ3VcxqPjux+nj2/kXJ++al3fxl9r3fcjrPzayLzble8NbsUWnP9+BSRRjzPMSOj22oHFNdNKyjJLerbGnjicl/lq9aMV7oH4AQb0nTqV5B59fvjrlTOul2/vPNxZOLv3ltkA5bZibXl69oLpvZUjClozj76okXr58eO7obzOgPLXkr7sdWXD2RU122"
        . "/elMQcTsDGERKLNOm/wUnD+xujqysDEyo7Ms95edaTMGwrJhMGkgjHkaxg5hB6SnsE7Kr9r3bhnRdGlHe2Xu49io+hODHpVNuF+xsvjntQEaAppDFRJFGmqvfnu3eFNTeFlnwZLz37yxK4ddPAJfl93n+0OL//nVWo8II4dmvjjIO2wgenhT746KaS3FQ1tKXn14aeFrg+DlJ4jhT0lPpsO/PhxRF1nSGl3WHF5y7ufsRcNh0iAYPwCmvQBj+sFr3R0jMqDj/Ibq4gn1pa+1xqb+fX3W/lmpX67tdeHnnAclq5vz1naEjxw9uKA/B22lh9sim5uj6++Gt8+fnKbJQLI2lKZBwtmgjZo3pEfVidz6kmHNsaebS147cWT0K2l2nxNS+UQPmZCuWSa8qPf2wOqpZEPxvPuROc1n5t06vqWPATwJBOdERIIUkaCauHSC78/Y/IcFIzqLRjQW5fbzwoGVzzflTXpcNLLr2pI/Y2t356YNzbAl"
        . "MxC/YuKQFbJPG5kRwuH4Zy90nZvVVfTGn/lD7kf6t0efflQ+sSUy7/ofS5aOC7zUSwxKTo9MaqqoyR5DdnsVJqS60jVzDwMyZZj0lKmlcOaD8Nj7heMfRFfMHip2l6CXDwYlwcHFGU2Fy5vy5nZd3Hjt1PzcN1xeCVL9MHwglP5namfF4rZITm3e2OsnZjzhhm6a0y9TukwFvERGOt4zK7FvBhz74sX7ZXPrz06uy8/N/3Zqfx/09Lt6BSk/C3/b8Updweyuyhlt4Yl5nz8zJBmeNmBSBnScmdlRNq6revmtgk2bcgdlydDLgP1r3VfyhjVVDu2qmvLxIqr52PSuWG5L/tSf9z0zMAgZmjnDQHsFLF8dHFFTNrql7MW28MTo1689pcHWGclNseUtZW925E18WDymreLFe+GXvt+asnmUvfn0jLqTU9rLljSW7xncTZZR518OnWjQphAFl0/Oa4hM7qx44+6pIf/Zk75iZOKy4XjuS9i8"
        . "N9iX+7sMzKlhWJoBkWNrqksXN5dOrfi2T+ST1IZTI9qiC2qL9w3rQ3oY8IrQPWCtPHvo6qk1jyq3dpVtLPpg2LKXEsdmQn8B0mjoFQSFBhY3pXg5NwMrctz1xRPq8599dH5cS/mi3l5QSfCwZjcN3787rO3cyubowrqCuUXfjNyYjc4fAUvG2ZaMIxa8JvWgYYAGzec23SmZ3Hkt58GVBStexTPM0BuBMx8MbT4z51F004OSj278eqAfC7eOb6k+OfdB5ZoHl/avmp7JU2BzAcaJIBJkCo0vHZtZXznnRvjJe7Enr+eNeL23STWBhJg0jnbY7JjLmuR1eXlY+maoqmDN/cia+j+W1R4/8IRmFWwgspTNhbAc6eVMa6ZktBfN6jjz8v3w8LunJ/XS4fQ3qx5El3SVvNl4dk7J/03vp4ObABFHGYaRNILhE32GyS/CP95/rqEo537BG10lrzyuGNB16bk/Kyc/Kl9+6d8LnvFCf7c1WbR5"
        . "ZauuuDRV9OpGUFdCMuuncQ+ekCbC+GcS2iKzH5WOfxSd/Kh85YxhcrIIfh6SOPjPh0PaYzOrT73SXJId+XlS/yTonW7pnmTursBX24fWnlzUWTSntSDn8flNzwahm2b3SLimUYaXMHwutz8x1Q9Hjwx/EF3SUji7sWj52a9zMxVIErCASA5KZ/736cyuy6s6S0Y35g079kG3F1PhpSTYn8N1lS5qjUyozptSU7Rj9nD3QC88lwo3Ct5sOT/xxqmBl/7bf0IGRD9+rqt8bs2xsfWFK1/vZ+phWLp78D5Bx9cHRtaWju6sGNZemF369zFPq7B1RmpTbHlr6ZudeWMfFo3qujq2oWRES+HM33ZnPi7OaTwz6mFF7q285c91p2TMwhBmjjYblCOJgOvH5zaXvNZZ2a+mIKO9bEJN3uw7Z9feLtx6I7Jp3/qn0yToJsPM1+S6im3VBfO6zq15f4ay8EloLRrZXjGh/cLWv+16zUdCgINePuyb"
        . "A/MaYrvbytd2lCxoPJN99T8jbv4x8dttPRaOZtJl8HDAoCavSvIorHjTd//cnAelo9pKJtQWLUmTgXaCgCWKCHy5+6XG0oXtFdPaK7NbyqfXlkyri86pK19y/tjsC8fXdqPh+SR4eGPbzaKx1/KGXjkxetFQ1xMkDNUh9vfXWs7MbC1Y+qD008jXW57goSWyt6VoQWdsUUNk44LxfokFinUSogY8hacq+N51L9deyr17bnDnnZG1ldkCQG+vIJJW3ZAZXpN1j6YQIg1LZvWoib3TGl7bdGL1o8iXAyWzZgMPz9I4IXOUl4JNOT3rT06rP/bCn+Vj6gunZQpw9rt1beHlj6Nz684uPv5Ztg8DlQCZF1wEQ8q0izGhOGSlwreHX6wpntFaML49f2hTYb8/zw9tKRzbWbL8zrFVe+Y94XNAdzXOfbpVs67QblUKaEpI0ZIELUkgU1QY86ypLn9Ga/4bLXmvt0Tn5wxTklRTkoorCBT8Y2LX"
        . "xZnVp56+e/rls9+/0dsb5xx9QmI3AbZMyXgc3daRN78tf8aFf2UPToZ0zaLJdo+f8Sdz7gDh9RM9k0z/3D+0s2hRa+G81sjagu+X9DQS0nWlu9cT4uDbfWPrC6fVnhz8sPTVx+fevPrHwuq8TV2VGxuOT+osnd5Zvuzyr2tHdDM95YHxT8HNs1MfX3+zrviVL9a4JmfC7kmu67+83HV+UdflndvnZGVpCZlutF+S65uDrzWUjm0pHtJeML30ywl/RejUhvLlLWU5nfmjHxe+0Rx+o7My58/Y3OrfR/0ZndhVMbmxcMz1k3NeyERl3ESTFpZyGCSWRMDNY3PbIq+2RXveO5tx/9y0pujq+tK9zZc+ab720ZHtw4MoeC1w6oucjtj6h7ElHUXzZz8Bg3mo/LHX3fwXq/Km3S7e2tsADwqqFQYGkBNfzSv95/TmkmVd1zd0RGc/rlxYXzCzrnjtx2+NNghI86ksZlYpWDMztbN8QUfRmJa8"
        . "STUFqzJ1UCiHwRMaAV/tfLm2YH5TJOfuqddq8iY3RGY/ury+49KWuuhbDy5/muKKO3RTxaqmcznN5yZ0XVvScGbz/aKDj0reehxd3hGefvPXqa3FR3ZMfz4DgxvHNj2oWP6gclF1wcrcUarCAi+RGK8AR+E0Avu2vX6tYvqtcy89rB5dWz7l5UzgE4BDQVVsKI4RJM3TTo2F1fP61ZRvry9Y2JS3vKvssz4kuM3gxk06i0iEWbXDxqk9OooXNp5+tetSdntsYW8F/nl4Xkd0dVflkq7zWwu/y+1jAG0CibErKk/Qdl528myc0z2ys19DbE7Xxfld5dmPKsbdLx1Xeyq7+tjcxvytV3/bOsgTP1ckKeBTLIZCqiKncJzGch5OCIiESsOIQQkNBQseRrIfRMa3lS0Y9yIjM+AWaIOEE19MaSrKrj/7XNeVnKKfJvhI6KYnKHboRsHBOf26yne1np7zKLawuXTNU2mQZJhkzaQFMF8SbbhJ"
        . "r8Jk6db/7H75fsHC9vy5zUWrTn81N0OGZJlJd8vJHPzvyLT2yKzWsy82HX+mvWj8nxd2tpXt7KpcU310bGPh1PqiJSvH+J71QF8Rvtk1pP38osfXZnXdnHfr9zF/lmxpOrn0Qdns9uj0jrI1hd/OHZBkTZYSsryJ3737RktsUl3ec235s6KfT35KhS0zUusqljbHsjsKRj4sHP/PdzI6y1c8jM1rKRzfkje6KzalsXBMQ3TFc1kuETcRJEJThE6SSThUHZvdUTSmo3DYn+VTH1ZsuXZ8W1X4b1fDX1ec+ujwpilPiKYx3aiHxfvb85e2FUy5H51U8cNTj89Pbyx5/dGVN2ujMxorNiyb4EmloK+KB5xxVnjyYOIfe0bfOrGx6ujy5rzVdScXtBZtbo397ZXeakimCRt4aFg5NaO1cF77mbF/Fs9qKtyYJgJtN/OoS3bC97te7Yys78hf9Ti8oevCoVv/XdlS+E59/r57Zw5d/t+BvgyM"
        . "7Ga9eXJubfHE2qKRtWfHN5xc3X5m2+OyDdXHJ3VdnttauuD3D2cPTSMySCj/17qbx3KaI7mN0Q0Lx/lpBGzOBCcrAkPRPGEfNlipq1pz58Lwm+H+t/NH/P7hhNH9qFQdNB5oDHp39456qXd3Nyye7L0dXlEXntESmdtwZvMQA3rQcW48RTarGPgJWDbG/6hydVP+6MfnpzQUz+mrwb5lQ2vOzGk8O+Fxxar6gtV7F2UNzgAPAxIZT1n1zGCHDQ5luOHrg4NaKuZ2lEy/e/T1lsKZn6xQYt+N/jO2rSFvU3Pxnp8PTezjgVQFQqrDp7K6LGmCpPK8W6J8qiuowZjnkObIkkfRKQ+j4+5XLsoeKfk0s0dmMz30N9tHNOfPazg1suv63Gtnc5dNVbqrMDAAUwY4zn0350Hhmq7oitaShZeOL+wVBJ/XJhlmOWD3hdCgj0xVhT6K9Y8Dwx8XL2wvnN0UXnbi6+nJMvgVV5JOh3j447MZD8sW"
        . "dFVMfJA/vCV/QkPhurbynTWnpj+umNcQnrlnntaDgh4UjO3nup23sbrozUu/vdQQzn5Qtrzl7NbGvI3t5bMbSybV5ud2VOyeMdIX5CFZhn8cHt1WOamxcEj72dzo51MGabBpZmpNxYrG8pzWglfvF0ye0AsKvpjYdXl1RzSnrWBKe2F2Z+zNpoo1g3vYBRJwEiMpRqHoEAFVf8ztKJzcWZhz78Ssd5f3yVIgRQW3mJjuQQIU+E3wfxsnPCzY3RXb2HRmcktkUtuFmQ+uLagvzanKG1tbMq2qIDf84wyvDZJQeCpA99QhmYlnRgYYsGGi1nB6TdfFtx9ENjw899Fn23N4F7gFPCCZl0/J6Che/KBg4p/FM5rCGzI04HCbROEqBv/3zojOyLqu2NbOvNV577/+vAyZDuhDwwteyMSgJwFje7paY+vuX8y9fz77ceXsjryN7Wc23zs+vSk8qSZ/WME3g5/0gNsCPUSo+M/Wmvx5DeHcmsK1"
        . "SyYm6wLglMPJ8sBQfNAIuVkoOZ7TcXP8rbPd24pf7jq36/p/1547Ov/37yf98sXsstOHboQ/mvWKsHGK1FGxrC76WueFiXdOTH93QfKOGemL3wgsye49e2xmzjD/4rF6W+nie6dffVA56XbejCwBJj7F1p6Z9qDkjc6iKY/LFjQUzrn6x6y877LzflhY9sfOC6cPl/9+cFgW/Hrkmc6K3K7Y3EfFSy/+kPusDNsmS23Fm2rPrGos3txVdXh5dqCXNzHdoAOa7FXdXs3jN5SADw/5bMk+8+jniNq86c1nXm4482JzdFb2SCHkt4b8XO8Qu2RkoO30ptYTMx+UzKopm3m7fM6lM1Mvn8y58t+JXRfX3f3vhK7Y8o7ytR+9/Vyy22x4GMGH8D6rL2TJTMH6+7hBCvx+4IUHJbNaI9Obyhef+Glaig98XnPA5/Ir8I/D4+ryZz4unfJnyeTr/3v90w19Lh1bVhee9fDi3PvnFx9cGhiaAr05"
        . "2L/o6RunVndVrW2O5XRWLI5TnwW7W4q310Vz7haPrC2a9Ojypu8Pv9HNG9+F/vW30Y2lo1ojL7WfzS35fOpADdbP6lZTubYhNrOl4I2O/On9SFgwlL12dOrDirmdRYvaiha3ly6oia5+plciywBCuzCGkmkyQELV70vaC3LbI4trilZvXzZAJIGkweIAnACJgB4yVP2xrfp/S7tKN3ad23T7zILq2JaSo3PrY2s6L61qrpx/+fjE2vCa8QMTBwctsd/e++XzGYe2DVgwhZn+asLO+eqdEzMfR+bUn8y5fWbFZ++MYbC4qEsXYOGUlLboouazo9qLJ9VFVmQEQJTsmk7qHHy3d2hz8fxHZTMflE6t/GHIqtEw7WmY8TzMGOIY28/2Ukric0GoK1taXTyuPjqupWTWf98Z8tvuoZ2lC7ouT79dMPjKqVGTn6MzpUQWYFvuoD3z5Xdy0b0LQk8EwGkClLC5eB4YUiAdXEDCckbhNRW5dSWv"
        . "NhaOelCytrVoc9XZ3PrKFTXn3r5duutWeFf2YNPKN7D68Ny7hS89ujausXByW8mSB5Vb7hZsuB3ZeSt64JePpm2c7rtXsKjqxOSua2uqi1Zn0JDJwleb05sKJ3dGZzUWTq0tmPTnlRXVBfNqitfWRt+pKzvcWPrJ0x749YNn4yRr4cz70dXlP6waIEMmDj+8M+zOmQ2NpdtvFW6I/rbmme6uXkEmoNA6zxiS5NNFnwf1GSafDKOexusji9tLs1tKJzWfWzbxVc6tgt9AkyVnbxau/Ly1PX/bw/L1V85Oaro2t+3qvKsnR7WWzX4QW9SYP7ehaHl1ZPOIpx0+zez2spIXY7UEw53QPeTq5cayWPjngWeaSmbWRnJrYyuP/TQzyQtuPZ6lz/DBN4fG3Dk7vzU650Fs0dEPnu0lweENA9vPr6qNTL9TOOPB5V2v904YHIDfP53Zdm7f7cKF94oWHj0y/JU0eD3LNLw77F2p3o1Or4/OrI0s"
        . "uhXd9lR3yPTA799OvFM0rrl4fGPegvCX0wbosCE3o6ZiU21sYUNBdnPBkqFJELTAx+t6NRYvu3Ni4f3YprriBbWVm5/ulcjSgFIYTnMyTfgpuHZsSWPR3LbytTVlb+9c95IugaCgTsomiA63BHNG+1vL9zXkreoo2XTn9NqxT5qeTIcX+lheyoSSn6c1lq5uq9zQWLLpH3uGp6Jw6cTu65EtlyPL7pxb03Jt453w3LayeY15Y5qLplcVrpoyQk3y2AknGELCqtx+nRc21hZM6qiYc690dUADxAkEHt+Qv9w/orVidV3hhKbisW1l05pLZjeVLqsvXVeVt66p/NBP72aPGZTYfGHjvdK5j26urS9ZOrY3vOCBK0cn3y0Y23xuyv3raz7e9mqmDN0luHz64N3w2rvhpdUluzbOH5gWcJK0FaVJYChWZkUes3TzwqKclDO/zOq8sbvt0s4rp+Y3XVh9u3RB7bl1d8s2Xi/cOGMEunSC3Fi2"
        . "qTEysSXyWkvxuJbw5MbwtIbw7JrwourwylNfTVw2juq8cODmqQ31JQfazn+djEMGA310eH9D/9sla+6WLb2SN+1ubEHj+dXXCpZUhTfcKnq76uyOoenw6YY+9wqW1BbOajm3Ie/ntck89A9AXx8U/Lyh8fzfqiKHbhS///V7s/umWBUMeiZzhuCSaEdqSA258aAAIwc5a8p33qtYV3Nhfe21d0a/THULQlaI89GONMo25ZmUf+zJvl24rf78+hvFc9qvbqyOLK8qWNpY+VbzhT1nf5m/eFpyuhfSAo6AD/e4EY8bCfjQlACR5qey/PDZ7icbL625F9vQcvW9f38+O8sNPf0JvUMJ3XX46sCYxnN77hZvaL+09/hX0wYE4YVucOPs8rbKdfVly++VrPh4a68lE+jq6I4b+W9dPfv2/WvfTHvZnc5AXyOhpw5ZOtyJ7Wuq3Hm3eMPd6I7dK3sHKfj2wLCG2KZb+Usbom8f/WTiE17YMje5"
        . "6cI7t8Or7hQtuVOw9Qm3qRsHTwfhw/VPtV98p/Hc+tjx7DsX3+7bPVHhrCKti5RHxBDZBRXH514+O6WqZMGd2Laty4e4OeBxhCMIzArJKnx/ePKtyOabecseXTv0j3fHZUiQqiRqKPid8MXWV1pj71f+e2VT9EBz6cFnA3Dl+JrqkvW1sdV3o4uu50+rLp7edn52cyzn6umcL/a/HpLjnFhI5FgTrMt9sePah5dOzb1etOhubFc3N3AOCMo464BPD067W76ntnhpU3hOY3hBQ3hxXXjlvfCa6vCmu+FtP70/pq8Bjef3V5dtv3xmfee1T0YPtPbV4a35nuv5C2rK19Wf3341f9fw/tZ0CS7m7bpbvvd2+e6q8sMblj2nCcDSwDDOuEPTGEWjKIsmajT0S7fPnpTy9eEx5SdXXMxbcSOy/lp4w/++nHJg/TPPZcLc8ak3Cg/WF29oiixpiixpKFlaX7K8tmR1Tcm6eyVbfvrg9R1L+t4r"
        . "/+RO6d/vlP1QfuLzQSl0umI1kHi+8OUBjs1Lex77aeat2M5bpe9Untx88fSOnw/n7Jj35JNe+OrtsY+uftFUvvNudNf/fbw4K2T3C6CTsGPFyOJf918t+rS64tsL+UcWZPftGbCk6BaZSnBLRFrI7xbwNAVGD+bLz+y+FN1/qWxfRXjfG8PdmUGbm7Z6STxAkekS+Xwmu3hy+jfvvhr5bd6Fk+uqinZeydv5789nrpiV9VwfW4YXUryQ4rMHvU6f7vLpSMBLhPxUKECm+BO++WTcjfK3rhTvuVX2t399tm5wN7ablBik4PkeyGd7sq8WH75YcKCq9JMfP17Qxwe9dPj3h9OKf1pw9ey65gt7wv/O/b/DI9qufXyr5IM70W8i/zvy2qDkJM6SKll7B7EnuzM/fLry3Ik91wv3Prr57f8+zx3Zz/zl7jE3Cw7cv/Fd07nP/vNp7nNpsDw7dC1vZ/PljzqufnwrcqRfiOquEUESxj0r//H1"
        . "vNrzB66UvHU+su/ZgZKhkCwuU05RZfDMoCNyfP310g03y7adz9+1ftFwn4zwKCZTrErbeiYj5af31V08UnF8Y+yPre+sGhESQCVNRCKkCTB1SOjCsSMdl/9TF/v2yplDs0bI80drn+8c+sdX2RdOrbgdXX8zvLLgX5OObMuYO5Hu5gNnAvg4rqcvOYXn5k98MXZi3+3KQ1ciO4t+3TIglWBNoGK2gIQdeGfu5dLPq6MH6yPv1Ed210X21kb23ys5WF3y3p2Sw1/tm5wzXKsq/bz+8o+Xiz4tOf7e+JcDGRoMTINbpe82XPq84sTulqvfr57eZ1AaXI18dCP2t3NFH0bzjqxZNjLF71IlF4U7gaYEAlNE1uuRPW6RE4kEEQUvC6kq+BkIceCnwEtCiAfZCYIdgpw1iYYUJo4kNt4gwMcZX58AARVIBwh0XKYosmBoDsQRpyc1gmBNJt4GAT4xWUowiHiH3XVXkIIQGY8HEkAaYe+jYAEE"
        . "QjRk+Z1eETK8jmQlIVWFHl5Lpg7pMvQP2QI8uGlwc4kybfXIbNDt9sism0lwU/BkJp6iQ7IbBvWmdQG8kisoCimKO131pkpCkLOmyNAnBIOzEnpq0FOFLAXSpbh+LShAQIaAbknyon4D9Wouj474PXjQTyT5sCSfOahDjxCkKBCn1YKGF8cyZOmZbsk+ytwrgPdNwn0s9PC5BqRKqiuhX1DsrVv6exOeTrUM7mbp54cQC/1CiRka9PbjSYJdtEGawqQqeLKKKjikqKZeXlOIgf4+Sy93ogAwMAnpqSak8pDGQm+PyXDE7XwikJChQHcZAjQYtKl3kpEmo6ItLutL5kDHQaWAZyx2O7A8xfEUSzlsAEmSSbDFieQMt1nnLC4bEIiDY0mOsolU/Goe4iHEQE+3I1V2sHGRp8MtEV4RJy2g4okYgIKDh030CYk+AUQsPopCgYiDwUBIh6Aclxx6FEQVWIWSWQdLJtp4R1xRmOn7y4v0eD8a"
        . "gao0g1nNqAMEEnwUBMk4AlQcPgq8VJweCYlx1Z6Igkwl8BiIVKLCWjArSEjc99JkUzfNqTpBQyFZtBkkSBgIKAQNlMLBBEBgJMe4gaIFQUoiSC/i5AmMljnaIxJu1iZjYJDxYVQUDMomIY5Uw2OwMpJg0yhGo6i4Op7B42JWzinxdlGwUnSC7iEZwSEZlGDQOI9IPpnmOYXxulmvwfESiTAOE203S4jLoEgFdYY4LpmXnwimp4se1Y4GSCRZQlUywSvbDdbkFywaHk/EZLnRNNniJiHLg/VKEjK8fEDlVIFRBDHo0b0i6hNtQcWu84kGb/WrhEekvKKQrAfdrC5jvErSQYlK0dCAABoOPXQsU0YzRFeGgmZ5qEw/k+Gjkt1EwCB8GmaoSNyhvVjQj4V8rqDH0jeLTvJY3YJDQB0+XgtKPpWQ0oxgqlv3SWRAITTG7hWJFEPTKC5F0dNlNsTakgS7hkKATUgSzDoBIdnV3Sv4BSJVF7sH"
        . "jIBCBxQi1c8mGXiWl0niHckCkqGSyQL2RLKRIuKZBuej7Cki2tPL9ksSuxtYNx3NdKNBySlTroAmBxXOz+EhjlIQhLQ4WJxWVdWJO2gZQVgzJyGGKrg5zUurBkVpNOlRRd0QRIXmVVKUCRKzeERGdDh0BBMdThFFVZbCcQvLIwyD+H26KrFOG2Sk+lnKQRM2RSQYyipwTpF38axDFhFdJWQRIQirLKssozhtFOFkAqonSddk0kY7wSM6Rdykc6REUiRCcAxPURSBu0TCoeBWBbdKhE0ibCLhiF/jSBdLIF5DpilMlgRJEpxOu6xKJIEENV5wmShzAmuzsVaHjOAqSXIuh0i4SKeZozGaIlCEYjgPyyUDRfMILVOiV9ZDquH/yziKxly0y+4ROL8sGbzgFlQz2DhCk/kAT7spkiNp4i9gOIPirAvjXEgcqOhTHBzu4lkzRYETRSXDigsEES+EIgmXCwGOsfg8tC4T8cVKo5TTZgUgLC6Z"
        . "4Ci7LTOk+DVEYqyagOg8kuaV0gyBtUKySKmI2Ue7DMpBmICwJHhlwS3LMieFfH6vJoTcvMbjHon3iJLGSkE14JcDBuf2CF43b2ispLK0R6RSvVKvVG+QZVMFKU2UAgylEy6dRZI9fI90w6/THp1wa6jXQAM+POhHgl67320N+jFZsAXcsk8zUn0Zmcl9OUyVaS0zNd2jigFPHIYsGJLmFn0+yevmpJAqZwa9ITXuu71TAzLlSvOpHpFK8kgpPsWnsnGDJUzmXRqPSiSS4fOkezxBWdZp1idIOs1mBZP6pKazDhfndGo0GVSEXinBXin+JENOCQYkQaRQp0iQ8dIwVKVdHoFNpnmvGUNJA3XwQAguRdXtiQpm8gtY0GVmUBRHWWciBg4ukfcwrMSpkpd1ym46mXOoHCbquu4ibaTodNFmJ5FICU6EMmOM1Y7FC0xsqIngEJJHUQZxkg4X5UIZ1EW5bKgLJSU7wpOMzAsKGh8G4ymOdJIy"
        . "I9MYxdAky9IuFCEYXlD8dgSnWTvDJcTBmhjWQrM2mrVTrBMj7YZfd+AuK+K0ETjYbWYEQwjalGD2aR6V0wRCDhlplJO3giPZnyLQPIkTCIKQFEPQEkKrOOsHgmFNiMtC4g6actKUCycIkhZ5ydDcJELZTQ5LokPkPQyl+7zdBSnJ7uRwhsdZ8v8D5fH/D4THwWVDOBYVRVrz0EYIV/yMkYoJPjsi4BRPizgl2ig+geJNf/0HZ7yYUZE8hp+jJbfmdzntPg9NUxAv72FQQ+YDmpJs6FiiOcPwdnP7gqKYJMsejgsocmogoMsKSzCGosYrghRGFBiv5vGp/r9KrvwSpYqU5FGMZF8g2efzarLE0TxNiDTtF1UvI7op1sOzQU1MMviAwRgq5jVIj054dMznxoJ+IhTAQz6X120PhGhRRlWV5XleYBW/L1URPV5PkGNpgnSoKh1K1oMBt67rSYE0nzukCGLAMEIejyYIMst6VAm1WzSZ0yUm"
        . "6JM5yoY4ITmkZKS5/R4xLdkrsWR6UkAXRa+qpgZCWWkZmiAxGJEaCCkclxbyZ6YlJ/vdHlV0K5wqsaIoqrrm87oVSUashM3E4KifpJMJwW/CUdxA7Tw4OTur6jSdIbL9SGeKy66yoiL5eUwzO5VEVHaaEAdF6qhdl8hU2mWQuCQoMsI7SA31peoE5+QUgpEwnHWpfkk2RFZhUQrBWZKROE5XFI+h+D2q1ysYHlrxuxhZ8Xs8SW6UclEM6TZCPOslcZUiRQRDGZFCaJedxAR3sgWhcNZFsmacM+OcNQ7WhrMOjHOBFXCRdFAoytGMpgoer5NhBcPLsKIp0e6wE6iLSwSUxBVdDSEukiRpiqHNDgtCEbjAO0iGlPT/B5Bnm2wiImAOAAAAAElFTkSuQmCC"
    )
    WriteResource("lap-stop.png",
        "iVBORw0KGgoAAAANSUhEUgAAADEAAAAUCAIAAACrn0LOAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAADsMAAA7DAcdvqGQAAAp0SURBVEhLPZbpU1RnFsb5NyZTMYvI0uu9t+/a9/ZGd0NDs4PGJTqZ0cyMSSUfMk4lVclkdBw1GiUaRaMSmiUgIDRNr7cXGkU0aFAQlVX23WanWRs8Mxenpur58r5Vp97feeqcep8oHyUNULIAJeOVMrdS5mQRJydzcWKejffTMUEquoGMDpIxfkrkYaR1rNzKobUahV2NupVYgMIaSKSBlPkZiZuVuFRyhwp1sgong7tojGcwLyv3s0iAkAdxNECgPkruoeVuWuIlJV5cHCDFQUJ8Fxc1YrH3kfj7WFyQjPPRoig/KW0kZI2ErJ5EeAZxskidCrGrJAIWE+OnowNUtJ+OcSlFday8So1VqnGrhqxV0w5W6VZyPlrpJymvQIB4"
        . "1IRDTdWybI1SZWNYB8vxKrpeTXso3EPhTgZ3KDEbi9oZmZsUe4l4PyUOkCI/ER/EY5vQ+EYsfrtzUVSAlHre31EfG3OXVNhQsU1FulO0FZzcbiB4PeZWScpEb5WI3qqgRQ6z9gopKUvSlFKEXZNQTev8xqwqGVPwdkxXzp6KndFlsXE2hrXpUmr1me7EXIuY/PndaBeltFJMMYqUMVRgT1alSVNjUluQ2HI0zpNAB0zsbSrulvidZg1xn0XrFLtcrCQqQMiHMzPdu+JqpBKnIcGWZb6VmXTVQFtSuXPyt4s0Mmem1qKW2faYq/ZnnE9UnzdqrmjVvySnF2jNt5I/sKcdcKfuqWTVXnNKbZLJmp5pMWVdYBKvatOs2Qcd6bnFjNKaknqNYYqTkwrSTMeVWJ6Ru6JRFho1P7JYZbapJIXz5Bj8GirIKsrEO3gtEsVTaJ1cfj8t3ZGRkadhLUcO9deWQV8rhHph4Am0NmzWV7u/Ohqy34L+"
        . "5zA/CfNT0PMcRgehbxA6XsKzzpGy8o9j3rMc3vfsxuVXHgf09MLwOLR3bjxsefLT1R8yzWfV7HWzeSvgg5EBQTOTMDwCvX3Q/XzEYy394silVFUJJQ/qObca8ahkUR4adVG0y5CYh+P8l3+H4X5YW4DpIZh6CbNDMNkDQy8e37y4+qgJ5qZgNgRzIdhcETQ7A/39MDQw4LafOrx/9IEfJnphdhyW5mB1BUZHYHIMxofgZceV/Xu/M6dAdycsL8HiLCwswMQ0zCzA+hrMToSeNlV8ebRQwxTGv89rcDsdL/hUKxJ7tcayxJSR4hKYHN8YGxSwwjNrnW3Q1Q4v2roKbj65nP/MUtpSXPF6dGJlcW5teX5r8OWw2zFYUxX44VxzTTlEFjcWJmF9AcaGYHxYMDI8vzU7BYvTv5UUnczJ2uzuhPACrK2szs4Nt75Y6B9englBZBG2Zp5W3SxPS/o5dqdbhdWgu6KE/USRGoyoSDHP1VghNAFr"
        . "4bnR/hNffHo0xfiFUft9etqltPTzSanX9/8p/8BfFls74DXA5nqoqeHa/t1nElT/Mhlmnj6G12uwuTo3/NKVd7b080/qT5+El12wsgzLS/NPW7/emxvuegEbaxBZ72h5fOzAH/+akQObawBLkaXBmWZ3iUnr4OiAjvGrUIGpnlbk73jrRwp7WXw90t+xMNEHEIbNRZgenfI5m04dzzen/i1G8m/WcN60G9r7lmYWYHkZ7jWWJBuL1Oztg/vg1SRsbMDKaovT/kN21mlKcd1kXA/4YXkVllciQ4PHPsiZamuBlUWIrCx0d/5z977T+w/03eEjY52wOQoT7UUa+jYi9rHEoxRdlI+SOqTRDQZVoZYu+/jAbMsdWJ9eCA1sLk5GhnthsAeetT8+c+bHJPNFffIlUxY8aoO1NVhZAt51HUVKcEXwyBHoG4C1CGxu+Qp/vpqdcTsn46ZeM1RUCK+mYWPr9fj4tx8dWu7rFXxaX5np7voqd8/l"
        . "o5/A5ABM9UCoc6upzqImammsMVnHc7jA1EDKXISkmEF+MqnO7UkuPfnV4JMmYb+mJ4S3Bwe37j+4YE79TqvLS0iAhw9g6RWM9wJvrzEaKjmdxZgOIyGYnIX19e47gbPpprNa6npmcvhu/erUJGxtwfDw8Q8/HGtrhfWNpaXlrdcAGxub09PCBoRD0Pnw6dmvy01chUrhSGK9SZzA1GygfWr8tp6s+0NO4ZG93+41HzuU89mHua9nxuHVOMzPQlfHyeSkUzp1QU4a3PdHBlthugf42nwSL1MnlGd8AM96YWkVNjbCQ70V/zh2fm9ayeeHYbQXIsuzIwMLTx6d/ejQYscLWF0Nh1c2ASKRiODZ8jx0PR0tvOI6mFPISH9RSu162mNURnkYqZ0WV3FS576kuYqr0P94tetBX0ug/QEP4SlYnIKl0HLLgxMZppMm7c0DWdB+DyJjsD4aDtRe1HGV6WnX9PoXN2/A3CtYmYPNJVichNVpGO2B"
        . "0OBWaADCk62lN/IO7t3qfA6hidWJiY25mZ7fml89eTThrnuad9p1KLfKQFs5zMUpPBzuYRUCk0eDVqvllanscP5J6HsEU52CDeExGOuG0NBS8917l859n5F0IUV3yayDxw2wNgxTz6cct/JTDBXpaVeUStufDy/We2B2DNZmITyzNT0KoVGYG4eRjs2W4Bmz9kQCA23NMDsJ05NzTx5e/PTjk9nmogO5xSm6MuGXxANasl6J8QqJCxNF8bS0ScfcMSgderr1s4+WS6+99tXA40bobYNnzZv17l+Pf5OfmHAalRXoVbXZZrjjgr7foLt5y2uryM22aHRFDHeDxMvSkjsufz8T8MDIEExNwNhYpLmp7fyJgjTtRQ61pOkgUAftD6Gzdd5Vk5du/AaLv6GlytWETYm4CJEHjfOh8T5U7EFEwjxVvff7WtHO4pgdpZioXEdZjFxphrE4PbHIbLiqoiqSkzxZGbcTNFVqrkAuKWWxX0xMSaqq"
        . "ZnfWDU5lIVlHgqmOUdo1XJmGvZ6YcCkr60J27qkk0wmC+IlR2Ewqq4Eq4ZDq9IRrGqIwVVexx3xVjdek6q0JtFuLexmZSx7Ny3fdpaSNjMJPyrezCoU1sUQ9g/s0dDWDWRTxRbQ8XxLjTksqUsjKFFg1iVfIpFZccdeov2fSeVVC3rBpNYGMXLchvY7WWWPFjTRpFcVYcfSmAr+Ck4XqBG/2bo9OUxr3XqV0p5NFaljkFi2t1lHVOqqCQ/hE1k6LPZTIh8f5FbH1lKRRjd1REV4GEXz6VU0HCbkblfg5wkZIb+MSn561s4qfY96tJRCPkgyq2UemRCeGWCUiDya2xfwuSEusGOJU6WoprYtWe+Rom1bjiN5xl8bqtWqvXl+GYtUk6SDxRjVTE/fOfT0pDC6LulikCtlVR4h9HMLjsTwW41fsCuBxPB5nx2JtuMhBSYV58lFyHyXnaSEEuhi5k0GdDOralodGeUqQj8R8JMZTmI+SBxlR"
        . "PSNyKxGnkqhjaDtNuQmEV0iChBAdt8MkKiQ4BncymIuR+2ixnxL7aLGPkgraPgZIUVBQXJAU+SkRT4td2znWoZQLTDwtAL1heqM3xzesfvL/Qn0kKtxzUi8r8bJSLyMTqkjEQwnRUWiP/t/bPC1906GLkfJvLre1TfN/IEFC1KSEWqdSAPov038AeaZAvasBJ+MAAAAASUVORK5CYII="
    )
    WriteResource("lap-closeAd.png",
        "iVBORw0KGgoAAAANSUhEUgAAABYAAAAVCAIAAADNQonCAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAADsMAAA7DAcdvqGQAAASqSURBVDhPLVRLbFVVFL0TIxEt73Pfvfece+75n3vu573XPooSHWBbEaKU0g8FxJHRxCqVSjQoX2troeCQkEbHRBMVJ6KDptVSWkqRnwPSBkgLPFpbrIISoxODeV73fO299tprbePUqVOzs7PbtravfmpVoFUcBb4SHoIegpR4Vi7LKPaVIBi50PEQxJ7rQkcI0dXVNT09PTk5aSwtLXV2dkahduych2CC54z4StiWGWilJBecSsGU5FIwzghnhBDi+35HR8fU1JSxe/duAACjOAz8dKoqQYaBn2CQC5ALKmM5jaPAzKYL+SiTSgMbKuG7AO19f5/R0NCAMU7o1det2fX2Ts6IY+fCwPcQrC7mIbAZxR6CmfQKX4nXXn3lydpV"
        . "vtTARqGOnl79jEEIobTCEwJ7x5sd01NXP+w+KAWzctk4CpALVlQ9XizEiRAfH+2fnbnxxusdWgUYkSiIM6msoZTCGCvJleQbG1+88OPknfKt3p5uJTklnvYlZyQKdbEQ9/Z0X782ffHC+fq6NcCGK2tqoeMKJo0gCAghyAXal2Y23dbaPHr6h7k7t/sP9wlOBaeOnQu0evedXb8u3R0eGmzc8AJwLMu0a4olM5OrLa0yAABCCOBYglMrl7Uts621eXxsdHbmxtEjhynxkAv6D/dNT109NzG+pb0Ne24Uakao52KMCKei0kJKiVygJA8DX3BKMGrf3Prdt9/cujnzwcH9R/oPLS7MT5wd29zWkk5VEYw4I0pIz0WCccvMGXEcU0qRC+IocOwc9tx8HGYzqbbW5p+uXLp+bfqXuwvnJyfWr1urfakkty2zcmnoVheKCLoUE8OyLMaYCx3kAoIRBLbgVEkOHOvzz078/defDx/+c/KrL4Bj"
        . "MYpzZga5oHZljRISQZdTBmzHQAgJISjxGMWC00I+si0zjoID+/fOz5Unz50dHhr84/d7Bw/sS1gQjNKpKuiAKAhzWVNyUTlqpSSHwNa+lIJ5CPZ91FO+fXN8bHRTU+P6dWuHhwYXfp7r7ekOAz8MfIKRY+cK+SibScVRYIRhqLVOmHNGpGB797y3uDA/PDS4/aWtyWqb21quXL44O3Oja2dnsRBnMylKPCkYwUj70hD/FaMVdxXy0f59e+bnyucmxuvr1iSiYM8NtGrauOH0yPf3fls61NcbaMUo1r4UnDKKDc/zIKxEWEm+pb1tfq58dvxM08YNyAUeggk1RnE6VbVta/vlSxfm7tze+dYOFzqlmqKHoBTMiKLIcRyCEcGopbnpzOhIW2tzzswU8hHBiFEcaKV9ySgGjtVQ/+zXJ798efs2RpGvKovk49Coq6urJI14vqp4dN3zzyVhB44VaMUZWf7YMu1L2zKTmZuaGj0Ei4V4RdXj"
        . "UahLNUVjbGxM68q/AY4VhTofhx6CSvKa6gJnJHk2jOL/TSl5QqdYzEMIOecjIyNGuVw+ceLEylI1cgH23OpiPtDKtszERYziRHztS0o8x84RjIqFOJPJlEqlgYGBBw8eGMePH19cXPz0k4HWlk1VTyxf9ugjjGLOKtlVkkehBo5lZtOUeJwR2zIdO6ckb2hoGBwcvH///rFjx/4FD5lg/j+GoLUAAAAASUVORK5CYII="
    )
    WriteResource("lap-playing.png",
        "iVBORw0KGgoAAAANSUhEUgAAABIAAAAUCAIAAAAP9fodAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAADsMAAA7DAcdvqGQAAAFkSURBVDhP7VM7joQwDDVOQhIljLSiQxyIno6C0yFR7Ik4xgiKUQh4lRix3GCbfVVi+/lvgAwhBABIKQGgKApE1BmIWBTFrWKzBCnlV4YxBgC89wDwer1Yyw8WGmPYMrlQSmmtAaBtW+eclNJay+44grVWSumca9sWALTWSqmkNsbUdT1N03fGPM/GGKYZY+Z5Zvk0TXVds+pK2jm3ruuZEUJgIccMIbB8XVfn3FWnc46LJqLP50NEMcYnLcZ4q7hhiXx3j4iO44gxnufJjlh+nmeM8TgOIvrt6j/tj2kig8f9fr95stbaIsNay4NmFR9BskdEACjLct/35zbYjOf27PteliXARUmZNE2zLMu2bUQUQkg7nqGUCiEQ0bZty7I0"
        . "TXPnn9ha62EYxnHsuq7v+2e0vu+7rhvHcRgGPtwrFL/YSAjBTcIMbgAXzwb3vV9Veu+rquIvIpYZiMicqqq893f/fgAnA1TMPlC9iwAAAABJRU5ErkJggg=="
    )
    WriteResource("lap-rushOn.png",
        "iVBORw0KGgoAAAANSUhEUgAAACEAAAAVCAIAAABHbRCDAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAADsMAAA7DAcdvqGQAAAfzSURBVEhLJdV5UJP5GQfwbHUVOXO9ud8ECEneK7cgnmvXtdY/bOuBdUUCcgZyvDnIHSyLrtZh1hlruy1V12mtdd16rqwzda/ZzqzV7ooHoEKAhCMJEK4QDjnk10n75/PX5/k+zzzzUFw400VADpRukWSSeRkWhG5B6CZJlgWhkwjTLGNYUMhCsB1qgSc/118orldAHi2PRKkuNccozfDlC+w4wyGHGvJhgzjNRUBOnGkWp3uVnGNagUfBdqB0ik1GtaIMBwY5FRy3iudSCewEx4gwasSZBhmTJLh2FWxV8I0oq1JMKxWmHmK/pUeyjATDquaUwm+XCdfoBKv10szq3DQdb5UnX2hEaEd5qw15mZXwWjsO1f/PSDbukLP9+SKv"
        . "VmTGoFoJtQ6hkwTXLOeaCJ6B4JkInlHONyths1ro3iytJdjlEmo1yrRoYKtWaM/Pri/IMREcI842YCy9jOHOz/VvlBpRll3Jq0eZFIecTSJMO8Fxq2ESYVWI0k0o64NtuBHlmAieWSkkNdkWdbZZLTIqYb2cby2U6CS0aoKjV/C824lyhFmFQBVSxiF+StNOTYkwvUrK9GxCdKIMA8axKQU2jEnxKnn/H72FYFdLaGViasN76quk7vX3raDtW9D54M2PX/fduHDLb/DvLjyCcnQ47+OqA2/avgKR9qUfvzpXvt+6VVmlFp8+tAsE28DTb0H3o/5rF6pxvkUtqlfxkznquKvJnDQryjARrBIp7UTRDhB4BKJdIBZaGe6dC3W+CXcly8Fni93fV72rPKjIba4pBsMvwXgviATmOtuMO7frCpXOX+8EsVfLA+1guDv0xc0yTGjAmD4tz4kxKHbRWh/OdCq5xTlphm3o4+stYDIY7+9YGBuc"
        . "DPcsT0bB9MjSSCDe9xjMhtr/+eletdR9+FcgMbg4EQIT0URf4PGtW7sJqeHQLhDvW54KgVgocO92pUpiVkAOnOrE6BRnboqfYFgUrIN5Gc36IpAYAImhqaFXr0eDrZdbPvv4o28+vTjd8+TNaABMBqeDT4+VHGgoLVoc7V6MD4CpkelgAEyMn/+Nr/bQz6ejnfMTwflwV/vtz6q0iFXNsUjTkka98O16WUalNKuiIOfGuSYwG54e7V1KRO7+9U8Htmm3S3i6dwue378J5kbjw10zka6LfvsfHHUzQx1L04OL4+GFaHiur2cl2v9Ro2VquDMx1jMz9LLj82vlarFFxbajmUnDxKX4lFCpjFr5DvH19QvRoc5EfGhpduS3zrp9G4iifGS/VtracmZm4NVYOADeJFrc5HkPCSb65ieCc2ODy+Ojib4AiMfa//PlykJkdrp/cSzYff+WTi40YlS3gpY0DDzKyS05erXg8Abx3cvnRqOvAEhM"
        . "DPecctQW/3T94U3yfRrJ9bMnxwPPRgcDy5PRfzQ3NtcUr8R6ZmI9C5ORvmc/gPGRmcHAYmJweWF4arJ3Ptbbff9GCcY1oFkNGsiF0ilkbopHyzMV5BxUwZ+cdic3+ToWjwYuNjccfEe9C4fL3it8dOcqGI8sTo7MDvVcPe5qPLxnOfJqPtY7P9r/r7vXv7n2t6Xh/oXpgfhE70Sse2qwvbP1SinBJQmaV56VNOw4o0SwxrBeVKoRnbWUgpFAIvQcJMIr4723L565dNr35ZU/LkYCYCoCpkbAyIBpx4YPi/eAeP/yWDAeevHg7vX9W9bPDbxcmuyfnepdnB2YHnza+fmlao3AoWLYpSlJw4RDepx1VMosgtO9uwuDX1wBM4OLwTYw2pUYeA5mw2AyNPziIRjrB7GBJzcuF+Nwc8keMNa3HEne0L9vXd5XgDXpi2eHOsDKWDzSAUZfdrdeshSKqoSUkxu4boxB0WOQUSN0FUprMU5FHr2l"
        . "bE/03hUw9AyEn491P0hEOsFUCIwHwXBP550rTQd2HSUEZ8t+CcIvQCwIIt3f/eX3ewlB6Wa88/41MBaYDz9bCv3w4trvPFtz6kQUt2ydF6NR9Chbj3Nd2my3UmDIzqiXc1uO7Go9YR55cHu+7yGYDEwH29rv/f1O87Hm93+hV4nN2pw/V+2ff/odiAZAoO3hJ2fsO5QlCl71dvmTm+fBSAeIPH18vtG5gWMTr/5Qw0wadShUg7CsCNuJQh6E4UToRoRWJs3cK0nXbREf3oYUFeSUFEiKMf4RIaM6j2UieDUEz7BVUbERP0IIdSi7BoMqZFn69SL7z7S6QnHFxmzbZpjE1jkkq+3Ct5KGCaXbFFyPgu9CIVtOujk71STJMCsY9s3Zlm3ig0jmvtw06yapeyNmw4QNWqlRQqtGGDpMUKmVlEqhWoTpUrIq+D8x4lAFxnofpZerIFJFI6Wr/MiaE/IsH0qjuAiIlGU5EOYxlcCNseqEa425"
        . "61xqtg6mWDUMs5JaI0s3Y1A1nFkFpboR2CajGzHmURm3TiOpQ9keNbdJQXfmrvGpOVXitHKEatBAZiKVFFM82ZQmNC1p+BRMMjeFTH5HnlcttKIMY06qXrjKKl3rV2X65ek+LOO4mt8ohz0Svh8TeQiOhWBXonyDPJtEWCcL4ONIWrOK1kDQzHlpno1C72aBjUjx4Ws+QNacxDOThgel+pWQX8W1SKjVcKoNZTXmC/0qlhfP8MrW2WCKhUfx5mU0YlyvlF+fy/IpeE4Fh5TDFjlcj7JO5cN2DuUUkeWVphuFa90ajglJq+RTvHjqB1i6X7LOh2X9FxvllHBooiVvAAAAAElFTkSuQmCC"
    )
    WriteResource("lap-birthBtn.png",
        "iVBORw0KGgoAAAANSUhEUgAAAFEAAAAVCAIAAACxJJUbAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAADsMAAA7DAcdvqGQAABCvSURBVFhHZVj5V1PZlt4hhMzzRMIoCKgIzkJRCIQASSBMCQFkHgQRREEZHB+lZU2WWpYoyJDcKWGeRGZISMiEaL331upe3b/0b/2P9LoBq+t1r/Wtk3uGe8759t735OwP/GiuH9F4UY0XzQ1A40XySfxZRbUBfB1w1KvxYmo/qvajqq8gq399xY/kB6D1IxpyFSzrAEv5jF36jKZ+RtM+I+kHaPpnNO0ATT9AM/ZR1T6i2bdoSSC5+4EJvUiRB9V6rClu6xm39ayHSPcgpR6LiVwCzwgg3YuneYlUL3GJLDH1190ebvhP5Aa6jhiBn/zRetB8cnYs14ORnD3kO7kecpwm8Kwl2zG1Bzsa/KcJ/kL7cFItOf7QLojeb9Ef0Q5w"
        . "3sfSD7BUEl+pHiBZB0hWgHBugHA+CUQT4JzrQYpdmN5lS3NNnHPbLrmJLDdi9FhM5BJY1iFhP4kUP3HBT1wiG4+I/dVhGi+mIruOaB9yRvLdaJEb1bsxrRvP9WC5RyWm+d9nstT8tZe0wtGManJSNJe0Gqp3o0UeVO9BijxIsddS7EWKjqIGUx85HFX5sSzSWIiGNIqlKIBiv7n0CJZiP2l3/R5a6USNTluGcyLFZUt1ESoXWupBy8iFcNWhn/1Yhh9L9+OpXiLVg2d48CwPriIR8NChI4/CIUDbjwQ4e9B8N1q8hxe7cI0Lzz0CoSbxZ/X/tZAWIaMj/9AKbkxL+gQtdaHGQFnqRowBtxhJ/qT5NB6shASR5yFyyBIr9KDlHuRqAJXk8xHKPFjJHla2i9bbsUq7VWOfyHDYMhxWtRMrcuElAd+oD7kduRQjq26c3J4b0wSgdWOkL8kdEulk5OMZR5wD/iE5u4jCXSJ7C83cmyzam9Tv"
        . "L2o3sZRtLNuOa+y4Zt2csTJ+fv5t0j9Xq5bepfvn9SvvU5xooc9Wtj2evTKU7sT1/pkqB1qxMW50Wqs2zcYvC60bo4aN4RIXavzwJnWP0Nmxih3c5J4rWkXSlseu7E6W2tEaF9FiR+o9k807FtPBfP0OYlwazP339esOvHIHbdybvr47XbZhzd2bLVhHs9Yt2d45w/pI5pZZ5bbmO1GdnzDN/vTtl6kaJ1LitpbZ0ZJtS8nyO43dbHBhlT6i3jFa5ESveIhUvzXLh+f4kBwgLYRq3WiREyv9j+32Dcy0QzRvILXbNsNHs9Zuq3bYmjaQGu988+502bbNsGau9sx2rKNlC291e0TzHtG8g5avjZd++XDzw/vKD+8b7NZbyyMNyyMNnxb6/1i8vzXeuj9zc3+2fmPc4FnoXcOvL1qKnEtX7XNVs++Na0jH/tKzDbRreazFPds5/860ZqnbtjbaXug+jFxdMXfsWHs28NYP41fX0aqPZsM6"
        . "avAvNfnmmhxYtQOr/jhk+DTTvjNe/58b97bGa+zotY8jdevma//te7Fn67Bbrm++b9mfuO5Ast3WNJ81+184e1C9E6m6X3chjg1hAFHBEM+FGCYkCuGUALrKM8ef3lgdf3ytIEkBkCiA6BA4I4GTLEhgQko4ZCZAT+2FRAnEcOGECE5JISwEImiQfYJflRE/2Fe2N9Hz/K5KQQMFC06EwaOuiw86U49LIZwOEXQ4LaMogiFRAslyuFP9zSpy7/ldTXIohAIcY0BUCETRITIYohkQSYd4HrTqT16UQwwNkoTwsivv43DbFtJ+03AsSQpRDDgthjcPKrNiKckCiAuGwiSwIzqXNcNrVXvxPA+SB4HzljyrnUjN4IOaY9zgsBDqMQ49hk8JpUEUOyiaQ4tgBuVfTloyv8pPORnJDI5i0aUUiGLCcRZpnbMKyDhF+/GuKU4MSgbwACJ5cFxMkQaBBMiNas8oFt/fftKpFQWBnEWJEMHLZ7XP"
        . "B+pDOaCgU6VUaigNYoW0GD4lggVigJwzyqHvm44LIZoDMRxQUCCawQinQpKMkSCCYxy411h6XsmLYpC9L3qN9qmHWxPdNfnKk3IIY8BpBXvZ/EJ9MjSBA/FMMKWIt5AipzXLbcv14NpDzuTfjM+St4uUP+64ImVCpIAazoczx0O+PcdLjmEJg4EfBJEiGPv9VpkuMUHJUnIgjA8mzenynGRjZrwxJ8yYp7x3K1/GgUhpsIwLBerkpiq1LuO0OATCmBDNB/S3xoGuXDkbwsU8AQMe3K14cLuWR4FogTCcw718PDrt5LFINi2Kw4hkhhwXUn/oLTPlhVXrY1VnJYpgCKMxlLTgkivJVfo4kya6p9kYzQuWUiGcA8/6C9fn+j5MXa8qVSq5wKdAlIBte/vifKRUBnCcGaRLFm4iBodNtWfTeHCdJ3Buq/xIlt+S7UQMz/py5SKQcEAugO7O/Lmpp13tJVIeSHnAY8Ct9pzaq5e5ISBgQHQY"
        . "vP+9ZxH9dWXixSLxcHHq0c9P6wQcEHOBFQIzk29npgb7uxqiZPRwQVAYHwZ/quhqS2MHg0LEUYjg6cO2J/0dMjYtnMcVUuHtjw/nLIO9zY0ioIQzWKEh0FSWtDbbO4d13G3JOC5khTNYURzGd91Vk+a2KazjaV9DODdExoQ4JWOgzzRD9BPmG421Z+UikHJZYSIu8ubF+eNhchqcEvEKzsnWMIN9ImvPpvPgOjeiAR+S5UcyP1mynIjhl0cGsQAYVHLffT21C/O/tzQZZSK6VMjgsaG+LttkTJcI6GIegxYEqvQT3545lvNNXJn+hBW719VZxGEDjx3EZFI6bzXcul1fWaaLkHHoAAlRrPG3rU8fFoq4IOSBQgKP+hsf3GmRcYMlLFDy4H6naQ59/vhmiyw4OEEsiRHCzbqkxYlmx0rf/VuqCE4QGf8MeP5dzdpK+/pKZ393qZgJci6HE0RRiBgyQZBcBCFU4LJBIqKx6TA+9PO5E3Jx"
        . "CESyqJrz4hW8aGcywzmh2SN0bkQHPiSb9DOSuYsY7l5XCbmUULGABnD5QvQ3KTECDlUm5DKoEBcref1bt06XpJSxOcxgCZ8ZKqRHiJlcCgiY8O5N97UmXaicJpFwhCIOh0cNCgI+hxouZUdI2G21upXZZ3c7cmR8YAWDQgqP79c96G2S8imsIFCKKUnxHF3GCSU7WAgQyaZLgmBqvGkGrVyabO1uTY3kUaK47Agu/Pqkdna6DrUYnzysENJByhCKQkQKvkBADxJzQqRCBpsJoQp6MBWmiNepZ8PkbJDRoDBNRHKeyApw1pJ+/np5znJgpb89qaEDxIRJmUHAYwIZKjwGkwISXlBjQw6GdukKwkVcCJWwBXSWkM4I49EUPAiXwE9POvq6axWhIWIxnculyuVcsZCmENMlHIgQUuLlQa8GGvraihScEDqARAD3+0z9fVUiPlApIOYHizjk9xLKpilYNCFAX4tuxdpmGyldne6825oewQEl"
        . "nRrFYQw+61yeuWkZMj3pLZbRIIYbzQeRgsmKk7OixVQhDbh0UMpDmFSYwl59ey40lA1KNhgy6ZtWk92qdVrVblzlxdTgRfTkJRlXOTBjf4sqXBAcIeIo+NTTcUxuCPBpIGPTLycfG33Xv7ry6FpzEpcBAjoo+ALs3btZ85vVqeFZy8vVubGBe60hAMwQoNPgp+/vfZzDn9y/mRDGjhKAnA7dtTnfd9WHsTkyFitUAHc6C7s7DRIRiHg0CZ95+AmQJyWXdiFatGH7YWuqfRmr3py5/fiWOlYI4QyKjAKvHrWtzXStzrT9rUstBIjjREXSlB0VJYNPbrweaK7MP6sUgoQHCgFlYuyXezcMLaaLD9rSfui+uIVX2okiJ5Eb4Jx1xNmLqZ2o6eceY7yUyweIFlN7b+ZeLTkZIQA5gxIn5zztq5kmbpeXhIcLIVbGYwHUl2qLr5wxZp81qM5UF13pbi0T0CE2nBMlZzVUFt69UZ+TepoLEM6G"
        . "KDa0GVMftJSFUllhLFEoC/7WU/2op17CBTmPLmRQH91pu1apV3KoYUxIlNKx5+2bxHX7bPOcuaa35aKCBspgCA2CVw9rF/G6j5PVP/RdiWRDokgaCtQf71St4A8WzN0VmtgIAQjpECVkTA4/v12nv1Zyqa8h5X7T6R2sxoGVunAtmTVhqsPYJrMoJ2p83JIpDya3GCuEnx8UvH5aGieGKC5Ec6FcE7+11FuoZkhpIKVCNA+iOHAhghHLhXAGfHtS+LCjLEYGCg6wASKFIGVAnCQoVggJQsg+xRv5rvFlT50SqAoqTcmE10+u/fakVc4mh4lp8F13HfF2IJoL8UKI40JJCn8Nqdm2XV3Fax+2JSuDIYYFSVJAnzeuWCvWp4x/6zwRJ4B4DnlRedlf5Jjt3ppqv1ERJ6eDkgXRvKD50V/PRzBOCCCBB0UXwI7WOTCjCyNTg0BsH2WbuS60+KdbqafEcEoIiWJ43p+5ON5UnBp6nEdebk6F"
        . "wujLzGvl7FNykFPglIS8GyUK4JycRN4Zbnv5pVNy0hAxQjgZCrIg8o51jAV5yZwfOvLWRu8MNGUlCchXEoQw0P7t444rsSJIkECcFH7s0S+ZezMSaIliSOTDORlMvFDtEMU7tqu/3DlzWgRxTEgWwavezNnhLOd80ct7CZcjIZIC56UwPKDem2ucHdI0FbNjBZAghkQ5vB1oShBADANiGaA7DQ6kxoka3ag+kAvmwp9ZtRvVu6wNW2jntvn+x+HbzskW70L7weLT1ZE7B4tPN7HGnekCx0zp3GD13sTA6sidXeLhhzete0TP9njn2mi7c+re0uiNj+Ndq5Y780M3/Us/eua+Wxhs3SXuOtCbTqz903Sfw9LvwPqX39fuf+j0LXfOj1ZuEO3reMfWRMfn1Ye++f6FNw2bY9dXhyvWhnNdEwULbzO3UNP867Jt8421960HC52beM4mcWUT06yOle5Zu1xEp52o/Dim3p0q8C7WbBI35ofb"
        . "Pozd/OfG8x3szjbS+Wmux4k3OZFKMs8j/XzE+SjD9qBaB1Lom25ee1e/9r6GzE6G8/zTHZujzR+HyryzFXNDJ3enMpzW6j8WehdfX115W71vbfMRzU5L3eqQac/WvD/f/vflu3brtXVzw4alccPS6MCb/22tx4nXLLzK3cOq9rC6XezqrrVwbvDy7JtLO9b8HaJ0izCuWormB/N8083r7yt81mv/tXN3eyT7y3yJy6r9x1Lt55lmv41MFfanap3WLP+cahtJ30ULPUSDC639NGuyY1m+mTzyr2i6YgMtXxkvWxgsctoanES9d7J+9V2+Cy0mnXyYS/8LZ4y8mu3hxY7xsp3Rkk8zJXuEdmtE77PW+Gzl3gnd8nD8luXswYxp/V2hG6vyYVVus2Htd7WfMHnx0k9TFVtjBV5b5fqo/sti89I7rW+61mUtn/n1m+0x7R/z5U6LxmXRb49k/2O5aNN8fsN88Y/lgtWxtC1U7ZrM902V2C16"
        . "D165PVTsJ0z2EZXfmvd5puDTZOHWkHbxV5UXverBip3oN25bys54yv6E/stUzfqgxoNr14fP70+ptswpO7jav2DYRjWeaYMD0bvw4pW3Kt8E6eFD/eP/cA6IHpjOixV4sUIvrvUSmSTwPC+mC1hI7SHSSJDiAykVBBQvUus6/DpIFSWQqbtwrQvLJ/UDEuRipKKAqw+VJtK4eIaHSHVb09xEujuQ6JP6AXmoFnpQgxcp8yEGH1rgw/K8WEDuQPMDqktAGyPSPNYUUhjD1EeNWG5AG8nw4BkuawCE6qu2cbilr2zJQ5vE/wDLOOisA0yyZAAAAABJRU5ErkJggg=="
    )
    WriteResource("lap-birthModal.png",
        "iVBORw0KGgoAAAANSUhEUgAAAHAAAAAeCAIAAAB7fA02AAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAADsMAAA7DAcdvqGQAACCYSURBVGhDzXr3dxPX2u5rdWlmpFFvttwxhBJCIIcSG3DvvVFNx5jeMaaEEkIIB0I6CRBcVWdGxb3bGNtykyVLlmzApJ3zfd9d696/4a6Rk3Ny7r3nl/vDXXetZ+2lebX31vs+u72z9UDAkjFnSZkjtgSo+AAV76cSfFSyj0r2U1sCZGKASAtYMuiSSA6QCXQFIt5PbPWbM/2mPL+xOIgi+rM5029J/ReY0/+EzH9FOt0tjaxg/8k0Fn+I3EL/NJHiJ9L8ZIqfTA6WKUEf/hWL9X937/+I5AC5hXabLhdjyfGbcvzm7EUfgmW231jgNxYEzLkBS5afyPATaT4yw0fk+CzFPku+j0r0WRN8ZNBIlym/80M79mekLNaBOXPWIqFz"
        . "5CKhW+g2ZIqfWgwszU/QkdMh0aEm+InNfksy7Zax6HdCaTazZy3ps0TyLE1l8r+hlaZy1rKI9D/4Svk9bJrQLBp/PAa/TaTdIBNpj//MoyXDT2T9CRmLTv6ZzWD/yYs9/NF/Bk0ozWY27c/vvgVnhinPb8mh+wm65CdT6HBMBV5Ljo/a4rPGe6k0L5nhpVK81kSvNZHmdJGl3/HvCCUT/GRisGVasKOExXrBQaPD81FbgqxlzpoKZo3Fs6aiWXMObSGSvERqEOmzllTam3/iDxLN2bPmbK8l22vJ8VoygyMf77PG++lRjPeTiQFLDg2a0ETayyAjdDUayXS0lpwgcv2WfHru/CuC9mCFIMvBCbU4mxKDQ5JC2y05tBuWzEWfF2dA0LGcWTLXG2yyOOOC9jyvJdtnTfDa4j1UhofK8liTPbYtHmuil0qmWaLr/zFtFx0m/kTo72xSaR4y30PmeqzJ9GjQI5MVRHB8qOQZMnWGyPaai7ym"
        . "Yq+5wGvJ9JKbZ6h4N5XsJtPdZPoMQcO7CEvmH8ieIbJnLDluIsdN5LnJTI8twWPf5LUmeK1baMoWA6bnCB2/j8j1WYq9RCHtCR0M7Qa9DIlcL5FP24liD1HsJunSQz8WBu25wTq0w3Qrawod/CKoFB+RRX9lyfQSyV5ys5eKp0Fu9RKpM0Smx5pHg1rkNCVIaA49/NZEty15msqfpgqnbWnT9mS3NcVtzQiyRBO1SM7i9KQJfUVk+U1JrsYNv3Xl9T5+z2crmjZvnzSVu6jsCUvKpCXLYyt0WwsmLVlTZIa3OcdFpk2aM2ashW4y32sv6Pr+/Tc92ZPEh+NU4pQtY7AxfsaRPU2ljpu2/tpf7qEy5tsKRhs3L3SXjzQmOQ1pTnOGv2PbsDHJ15ky15c+WL9h3JjuteaPNaX4qMxpS8J829a+H1a+ajngNlROG46ON+173bl/0pI1TWZ7bTnDDYkztry59m0TRP5s2/Zxki7d9pL+usQZ"
        . "e8F/Du9zkWnzbXkvGzYFuvPcLWnD5vWBznS3Y6uvJd3ZlDBpSpwwJYzq176oX/qqe/OoccVA7ZKFnowx4xanucBl2+GmSrzW/Hl7/q8dZXNkvrMuyWPNnrLmLwycHtKXudvKB5sSfW1lE6Z8j71iTF/i1Of67KU+W/4Mkf62vWjamAxzROaCI2velvK6LWfwWYKH2uVrPj1qPDRlr5hy7BwjdnlaDs+0Vga6jk7adwyb898OHnhpTHfZi180pXvbtnnby1yOfHdbqat1p6/n4ChZNt1a4bJte9GYM23d9qI+29tcMdxUMGosHad2eFr3D+pLh4lds72VPY1JE82FI+ZyX0tVoK1quL5gwpztdqSMGN8bNcbPNZ+YNtXMEHe89tszLSdHLeVu23Z/255A575RorS3Lq+nrsDVemCms6q7vsjXXTVh3z2gLxxqyh1syHTbyzwt25zWYqe9pKchbcCQ1deY7murCLTvf919eK6zYqalaIJI"
        . "mrRvfWnaME4lelryJsjiMXulq+30tOPgrKNi2kDvIW+ayxc6do8ainpqyyYdF0aokyO23R21GaPmHdP2I0NNe8aJw1PkXo99l9dW9LIuwW1J9hKpMFkf7zYkzLdkvu0u97Xs7n2+fZyoHmy62Nd0orfxWPuPR0bJmgH9hTFbzQhxyt1xdrz5wIhth7f7wETzzjdDZ4ZMFa0/lA8ajg4SF8aab3bWn+xpOjNurRklLvnabs113On6ofJ/TD97aax+ab485bg9TF7rNVQPmKudjmp3142Bpov99RfHiRqn+fiUbe9MZ+koGR/oKx9qODxmuDVh+fKl4S759a6X5NE3Azc7n+51Uuec1ovu9pvuzjtD5JWOxjNjrbcGLZc764+P2qtdLZdfmKpcjjMzrZfHHNe9vQ9dbZ+MWj8aaKqesn0yZrr1oq56zFTjslbPNJ970bRngjrydvBay7c7euqO95uvdBsu9NRXznec8xL7XE3FE/rswecZ"
        . "LtvpAf2FftPH/cTNPuKo/8WVMevZnh+P9Px4fMxyYbDhwEvDzl+HqqbJ7HEDfZ7Db12FU4Z4jzVl3JRl/TIlPgLeV8BSIXwQDivVEIXBe6EQLoClUtgYA3uyQh/UbOklDjvbqwao/cT3pStVsEpJQ4dBjAzUbFCzYJkY4jCI4cNSDKK48OPtI2tUEMmHGCEsVcBydYicDREo3T9twaHwL+pblfHU1+Vzg2ecrfnk4w/XKOmGMXxYLoGNcUD9UOl4cmpdKMRiEMqGWDHESEHNg2gZjVgFrI9l78le9uzu3lHbJz2N1VEC0HAgAoNoIR1CFA/iEIhmgxZgJQZLBbBKDO/J4cqeDZYvjm8MZ6yQQawcoiSwKQbqb+e4jJWvWyqniQLTZ+tXSeBdJYTyIQKHjSvB9H3F9SMb/xJGU7ROC6sVsC0BBpuKJqm8UX2Cm9gMv3QXTJo3z3UUzrTsGDZXviOBSC4oAIQAMiYo2BAl5qrYoOaAkg2R"
        . "OKyLDbl8bFOz4dhI1/UB20dKFkShECMWiFkg4YGCBxoBLFXwlsq5WjZoWRCDQb/paSgf5ExQ8UDMhmgFJuWDlAValKsVMMUAoVxYroDtyWHWHw6MtFZ2GnZGYRCJQiQCSg6oUKj9qqrb+OkyOSxTQrgQtAhIOIAChEo4Uj5I+KBCQASwMoxZXZnp6fsxEocICV/J58lYLCmTqWbxVSH8cDYew5eEAUsLoGNBGBeq9+c6ntyPFjBlACqEiTFgiQRMDyoCLTU/95weJzMfXYzScWCpVCgE4APE6WC87+Gn54sjeBDBh6US0HEgaw1MNR+e76mYJJNdZDx4qWQXlTjbUTRsKRkmzywVQyyOSIEjY/NUKKpEeSIWaFAkRqEIx6UYgIgByyPgzrV8m/FSn+OzCAngAGoBphIjPBaIBQyEAQKgmVVyIAwJwQHa9U+1GCsM50YqhUqco5IhMhE/SqNUi7BQMRaG86LEXBwgHIObpzL7qLMvW2vC"
        . "MLp5KMLSCCFMCU3PLrcZH4ZiECFlitn0yKnEfLVMKBMhKJeJI+x3otXRoSgCoBXBJ9UVYWKQCkJEXJYcE0j5PI0QV7AxnUARIVCE84QxIjQcBR0CJ3blmL67H4HxtQiqwIQiDoSLoPH+/r5nlSNN216aNj+qDo8RwnJNlEaokWMCtRy6mu+d3ZcuB3ohxuDcWBxy13PHHUddzdvGqWRf81aYa8sIdGb7OouGiW3O5qsxOMRKVHKWTIbgGI+tlgtwFLQylB8CEr5QwkdlCAfnQ2n+CtJ4vd3x2bIotpQPSiFfIuKEMCAuVhUbJcU4oJUwI2SsCBlrVZSk9uuPZQigHJCIQCwCNgfiE1YlJ616/z1NtA5BWBCKs8JELC0Ch0rjO8lrgy2fKjggYTBVPImExw1TQ2PdDWPtPSETVCKQYiE4yhQiHIVczGCARCrkcRmsEEC4IEVhiY5flLH63aVCjQaWLMVXrVLgQhDyAOdAmAiVciBGgS0L"
        . "RXRSWB3Lvn6u1N70IErB4QHIpGKJiBcjB+rxqcH6qilql68388fP3pEASBkSnKdUyaQaDXR3fH75WOEKDS4LYavZ3EgUMtby+wz7+vVZQ4Z4p+kDmGtJm7RsHTKkDBG7nC03JQwQM7g4S8IGtk4trbmwT19/99l311YvV2E8lojPl2ACOcZYFYe0Wz+j9Lc0UtDIeEI+UyzmRkTJ7n1W3dnWYNE/6m6p67HV2pq+opo+bSEfhclBgoJCysLFIUoNt6Wjrrv7uY365vKl/QopgxtCL141H7I/jO6mbnUQH+MsCJcqo5WRXAgRCeDJt5c7rd/KBaDGuRIBlw2glKDnTh0w1n/58NPqxM2r2QyQSxC5mIOwYfkSPmG42dV2r6/nrz88PrNhvVqE0Zzq5CjOgjsX97QaPh5w3O6xXumx3bA3fRQhB1wAbBYwAaQ8MH1/6YXlsqvt9FTXrjsXlkWIQIXIZKhWIZGqlNDe/KCqIoPerxCFlCHQ"
        . "8iFrHe60n5xu2TnbnjlNbIA5MsVjTnVTJU7qYI/xog4HCZ8lxcRCniBSKzI8v+IwXhrs+vj21TypGCQ4vb74AO9GIOTTG53m+wqUnhpyGc7nMXGc9d03N7ranlCGz1otX451UEMtdT32282WmlAcZAIQcgFHQ959T2uzfdvTXG+p+27PziK5hC/ggFxIb9AHClb3W6+2W67IMVBI+GIMFQm4SgGj/stb7YYH4TgIGSwlppBwMTXKND6+2GWs7ievfXZ1uwbnYnwBwhfwuaDTQBt5cYCsGiSq+uxXV8YCjgEmYCuEqIIHDy5vc1ovj1r2Tdj2DVNHu0wXNEKQY6BVo1w2yDHGF5+cb9Z/4hp40mG+8+WdQ0oU1CKOSqhQifBQBRjqPjp9qFgtFGAhmIiJ6TDmjuSY3tqDE6YiZ+M6n+UDmCeTvKZUD1k6RhxeJFSMgESIIWyuhA9PHh4b7rzjdT66+1GeLgwkUiaPSW9hGh5Mtj8dsn4d"
        . "KQGUG8JmsqQSIRNAI2OFq0OUCKj49CGGA9R+vaPbfj5SCgo+CBkMAQOYDIjWCaRs+lCK1mm4XIjQSfgMeC9S8LCmfMB6ud1ySYKBBA9BEY6Qz9GiXMM3d/XfXI5ThYi5PJ0sXMSim5PfnXS333z98uHlQ1tDRVwWsDgsvlzKDddAh/mY07LTadn90nZuVZBQRMBTYLiCB19cKpmiTk5ZSjy24jFqd6/xVGiQUKWMLRWzhHz22pVxCow+6ORclgblK4V0vAJg4xx2XASnt/2bGxcOhIoxjVSLMRExQOnm8HHi9E/dh3zEh9ONa2CO2uoxJ3qoojHyQI/xwiKhuFAk5ItUuPDa6d3ffVp1/9qOlA/D+RzgckGOo0qMuSZCMNbyXb/5cx0GEoSNIagYE6qkOBdAJgiJEvOjxWwtj06knn6e3dt8UodDpJSnE8m0uEqM8vkM+lHOBQnGZTFBKcMQJuQlrPD0PBu01XRS1VIh4MIQHpeJcbka"
        . "hGP45m6b/q/vRiMsACGGiBCeQhjy8bnSJ3cqvrq6I21dmALh0qtKwJWLYNMafqeh0klsdxLbX9rO/DtCp23FTuueHlOQUJQpROlNAxegalyKMUDEAimLrxPJxByGAuFLebhMwI/SQjN572xloQAAFwgQDlOFwPbUyCH9Ua9t17Qpft66BeaozR7LVg9VMEbt6zGeCxWDiCZUjGMyMQ9ZpsUjxLAiTKCTMCQYXyYVSXG+HIWaquzW5zX9xk+VXJAgTJVMirC5MgQVsTkSFitUwFGy6TwmQgTPv8puMR8IFYKaDwJg8ICHsbhqnC/ngVIAfA7gOE8s5KtxJE4quHIot4+o6aJqFGIQixg8LhPlstQINHx5vdXwIDaMw2CCRI7K5BjKg1gVO0YCS8QQhXOELGZUaKiIByIeXDyyccR+cpwoc5JlQ/ZT/wuhj6qLJqmTE0TRH4SeCcVAjrIxQYhMjPIYLEEISy1Ew2W4nEvHIuPxVKhQzBGi"
        . "DNDKocN27/al3dEaPo6wJUJmjAr25cUONh2mX0PrNgTIRJiz0umo25brtO7pMi0SysCFUg6Lr8AlWiFHBHQqKkcYfDYLQ3kIH7Zu1Nlrz/dbLg8SH4WL6O1PwA5Ry8RcgKW6cBWKhmKcMBQUHAiXAFG/o81S9W4kLFFhMq4wXBb6TnRY5d7cq2fzLx7PyM1+ny8ALhPEXJ6SEfKektfy/HyroUaJg1TMFvBZOBqixaH+m3PmHz9WiUGu5IuUAjbG4PLpxFCL0vmWmi9AGGyFGJOikLZR6Xhe6Wk/MUEUOsmiIceJRUIxvkCBSf5EaKHLUUgTajwXJJTL54BGiSMcpoAJKBPorIYLagxUGKLg4yIGIuEyl0VAX/v9yyfzUAaoFFwRCioMdmaGjtlOv+o84jKmuho3Q+B/I1QsYOFCqRiXS4SYGmWpBKDDuUImfQhyOYxVK7V1Ty53mS/O9N1urz8WJ4dwJYvPALUEjVIpvv3sM6r2eaex"
        . "rtP4dXvTR+3GM13Esbqvd+MAKi4ouKiMh74bp2kmHrVbbprrLn731UU+FzRyCQ8YSyVyLYDpq+PW2ksKIchEfKGAK8NZkUowfH+2i/gS54NEwWUJmSEIA8EFYgRTo9I4eaSEgUkFIjHGWrdKYn56zNV+7oWhYILMdlKFL+0nVsfQCQbGQ5WoTMWFR5cLJq3HJshclyPPad3dazwXioIcESAchlYlEvFgw5qITWuV7y6FdSthaQQo+CFKnkjOxtUIL04H3Y67d6rLloWzEB6gAtDiUJ6q6Gs65LHtcxM58/Z8CFg304Ra85z0kqf3UAmPI8GkOl1ECIACAw0GCIBKxIkID1OpZRs3xA33P+kmzk10XGyrr4wRg04KMoSBAqzUKZ/cu+tsaX5pNfebnvQb73U11XQ2XhpxPIjDIUaExohkEoDl4Xxz7bXRzi+bTXeePr6mUfHDNUoUWHG4IpwFpi9P2+uuKbEQMYII2HwZxo6Sg/H7s33U"
        . "1xIOYFgIIkEEUgkPFcWGL0NBGCaKwEAoRaUaKT9xo2Ks+7qrraKvIX6KTFsk9L1okAqYQq5IhcjVHPiiOn/SdniCynA1ZzhtO3qNp+jFJECFHJZGiihE8PXDk90tN9odJ7tbKx/eydLSb2u4GDARMLQiGGz5os3w6a2Lu/569/yj+xce3N5b+7Ai0Hfdbd0/oc+etxfCrHWr25LothaMkQd6DRcjRCDlsaSYKATgnTjdsy+vf3HnWJgYEAYoZSJGCCA8ePz5yeGWq936Q1MtVyIQ+iVVjjDCxEyVAMJQ9gqNKozLjxEJ1oQJ3tcxV6nB/uzjFWpECqBisUMRVowKSrNW5sZHZmyMXrtSi6Mg5IbopGIVQCQHHE/OdhlvhOIsXIBygI9z2OEi0H91rs/4VRgSImADm8sCDkssxe9/cuvR3VtoCGiEQiGHpcBZ0Wp4/Gmukyr3NudNkWnjRNGw7dSaKJDxmWK2SCOQaTjwVXXmlG3vhDVp"
        . "uiV5zFbSZzyuQ+lNQ41hoWJExAL9s4svOmpaqd09bdvuXFkbiYOOJwvlKqJx2Ttqdrv+04c1e9LXR6ZuXpEUH7vlffGBvIju53td5N4ZsmShtRTmrKmzVOZvA4f7fyyfsN+IxECHseUCnkjAUeCM+u8u91D3Nr8n1IpBKAiRilC5kLVlbWiPoXqUujDQdHoJBlGikFARXywAHAExH8RctoyNytionMOUc+lsqZt6ImLSqXuoGMG5gPEgUs1RsSBcwBWzQIYxozQYzgQtA/I/kLbXHh3v+ETBBzmCqjGtGpXLQ4D86uOhxuehELJME46wuSjKEqBgbLpK6C/mpWoFDAhXsUPlTAkHChKkk9ZjM7btk+ZMt718mDie8A5XBCACrpaHxuGMb6+k+Tv2Oi1/GdK/O9uzrd94UBECYQKODkWVvJAl8hDD41N9tnP9zfsG28t++GtiKBeWiTRqQOOEkigE+s0PqgrXRwtBxoclWrYWgfVR4Hac"
        . "n2s5MvA4MWDNBz+RNv586yxZ9qJ226jpQjQSvMUQQLQGQRlgq7/gbL/58HpWjBJUOL0ZaXDWKh372Z3yadvlaVvN+wrQcSFSzFLgIJWAHAe5iKlAESWCKVGeEmPqpEA03dPK6LcRjAsiFHAhyFBQAiyXCMOFHCEDUAbIOFC8SWL/dp+349yI/axORL+PalBUGhKi40Dz17eGnj2KpK9RWBiABAExBvof9wx3n7t/c1OMmn4lDZOAlAmrNdBwO8Nn3TdDlrzpOjBGHt+yDGQhoOWzY8WCWAwenF43asydsKwbs6ye6y0Z0O9cikOskL4rUYbQt1NNjw6NNl8cbz/aacq6fTY2nA3LMFQDEM6C1UoYd/y1Zm9CHE5fPtHJNQM2RYKLOP5z94mJhhyfKQv+3lk2T+TPWsqHn5d1fl/xYQQswWGZAt7RgpgBjY8Kh8iDXfrdKe9DrBqUwbNbJ4DzZdGd32wfeLo3ORp0TPoiQykEqRhkOH3o"
        . "03kyGoSQvqG5c71giQ7kwXxAI4cwNWhwCGfDChxicIhTQ/J63sESzbObSW/6LrhsO+yP01ZoIUwEWhS0XNgUwbA9rBp8cjIlAt4R0RadCJaFQe3n6ROdh3rNOws3wxIlff8WgUKcEO7sj55sKJmoy54ylLU/Ls1cTV/3RQlpsiJ58OTa+lF9+pvO5FcdCfNdec3fpaxT0yGskMIKCawPhYa75cPGk572E+OObQ334t8Vw2oxrBDCchFsjgHyq7LzZZEfaIN94vTdY+670P9DWYDaEzCXv7YVgqch9TVR9JOt4m3Lkb/1XxmsO/jCdHrEXuPqvt1Wt3+2q2qu96C7teKFZXev+ZR74MFE5/1Bw/nhugNey6E39uMDP+wcM1VPtt7rJa53k1e7qZpesqaXvNpLXO+z3KSTSsuRn9z3OwxnukzX+sm7HaYb3VRNP3He0/zRFFnTXneqpeHYROclX9+FaWqfy1zibyn6bfTwiH3/ZPfFyZ7r"
        . "fabTnd8f9lKX5siqts9zBupPOh23h+0f9ZqOz3ZVTdvLA50HemrLeprOjDruTrbe731+wlm/06svfWOteG3bt9B9pq9hb7/pdFfj2ZfkldnuG9PUvhkqb8a84eWzuGky8aeBwy/1R1yOGy7b1QnqYvfTAz8P3HZTJydMeybJ4sH6/JGmUz1PTjuNl0ZMJ0aJPf/Ndc1lO/rSWDXquDZEXR4nz4007f+p44TPtGPOtP0VWQSeH5PmGvN8dXkzDcUT9UVucpfLvs/XXdVdWzhiKBnTZ0yb0saaUgIdu/tNZS/thwZMB9yOo27DtoCxbN5U/sq6128/+qJh7zR5kgZV5aYOu6mDburwDFk1Q+2fMGeOWbKd+j0T+lMzxJVJ0xmPrcpt2z1jLZ1r2+1urxyxHRymKsapnW5Dqbs+a8aQ6LYkTlizB4jMF7a8EWvRDLU3QO35uWW3nyqfJPZNtZ4aJisn7Qe91nIfmRewFb9u3zdlreyp3TNG"
        . "Hg+0nVlwHHxl3jbxQ+7407wJQ6GTLJnuPNBnKnth2e1uPjRhKHYbM+etyX4i3kclzzYXvagv7X1e7m0+Mt9xbMKwPeA4OPS0cPh5zpQpI9BaMms/NNpUEWg/PtO81+UoHDKk9T7LGCf3TLefmG4/tTBwPtB8aMZY5vw+fbax/JW5FH4iCucbsucaC95ayyfrUj1k7qg5xdde6KKyPZasN7ZcV138L61FHkvWtKNk3F7qJEsCzTt9Tbm/WIrf6HMWLEUBa/mUqXBaX+KmUeQ25LsNuW5D/kxT0Ywh83XLhzOWda9sO6Zqd7vrDwfMlW+ad04bE8fr13jILd6W8nHrtsGG3LGm/Dlj2bw+9z8cOe6mdYGOZFdb/GRb/Lh18yxRNG8pnTWkTjZtHaxPn2nfO0ZunybLphszFohcvz5lwV4wbsjue57qNBYGmnfOW4oXTKX+2rK35N5ZKt/dkunryxtrT3d3Fntayt607vi5dfvPtpxfWnPm"
        . "qbRXLYVuqsRFlU8aC7xU6ZQ++03z9gX7jt86ds1SqQFHhtda6DIXzTbvGDNm+9sKXVSmy1w0YSkbIYsHDNnjloJpc/6MPtfXWLBgqnhlKIM3+pzZZ2lvjQU/k4XOJ38J2JNGTaunrB/MOVJnmjYvGDOmvt34G1U08niTz5Y/RWbM2PJeOYoC9Wl/Nxe8bch81ZA2R2XNNWf7rRl+a5afyvFTeX4q308W+slSvzVtvnP5JKHzW9NcDSWu+p3upnKvJXOqae0cscZrWuu3FvgdFTPkrjf2/X8n9weeZf7NnDb9bPl824Zx6h0nsXSS+MBdl+l5muOp2zLVuGlEvyXQVTZOZAVsxQF91ltD1uuGpDemrdOGDfT/0rYts9ats40JC/rst/pdv1kPTDZtnrR9MNa2so+IHbWvH6e2uo2Zr6niqR+2BPTprrr4WYr+63u+vXSiMX3GlDvdlDxPZv3sKPjPruLJhjVTTeumjYkzlhwPUfyyLv1V"
        . "R/mso+RVyz6fbcd0S+6EPclFJvmtWW9tRX+z7fqVOLhg3AWBxozXxtz/3rbrtSlr8JuVv3Zl+hzrxwwr/VTCT9bMBWPGT8bst6bceWP2Qluhm0x1mRIXHDlvTZn/ZSv+xZSzYMx4bcuYtSbRkViTZik6CZsls2fJ3Fkyb9aaNN+xYqhe4TZ/+LZ1+0+t+zzGArdp67wj4RW1dta4ds6WF7BuG6/PnjWW/t1e8Yup6G9kxmti0689iYO1EYO1up+70/6jdfuCpWyeSH/bmulzpLnIpJ4n6+bt+b/Zi141pvxkSl0wb/Ga/zLf+qGb/GCW2ujTr39ryvyNqnhDbBt+ujbQHh/o/aC3See0rpnvzBqv3/qTo3z6x6S/t5S/IrLetuS5TFsCjiyPKfONvShgyfAZknyGra+tKePPV7+2J041fugxpXuJ/Cl99qvmkrH6VB9RvtCxZ4LYOtOS5HOkzNvS58wZ84a8QH0ZPUODApicOXPOosyI"
        . "FoksaneCohdaBhFEUPezKMeg/87/h33O/A89UFCm8bsiZREZtMW6iQb9Vcai1CBY83eNDV1t0UgEdThBoVUgKFGhFUXWBLom3X8WrWGhkoNiixRa2EL+Q3VDi3kWVS2LMhM/mUzbzbkBc66foH34Q+uQHFTB0PqRoEplMahF9cc/tT2/i67+oecJ/npQP/EP5NJ6i0V9Dd3hokIrJ2DOD5hz4V9FQv/X+Kci5f8P/E7E/3v8Tz/pR+dV2yFMAAAAAElFTkSuQmCC"
    )
    WriteResource("lap-closeBirth.png",
        "iVBORw0KGgoAAAANSUhEUgAAADYAAAAVCAIAAACCH4oSAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAADsMAAA7DAcdvqGQAAAwvSURBVEhLRZZpcFTnlYb77/yaX5OpcsaTCSDUy1367lvf3oXEogC2sU0SHGLHxmU7JHY5tuOJl0mcCTCOcdlYbDKIRYslQEIbklrqRb237u29W2otraVpJIQAE4xjBOhM9Ximpuqt78/31annvOert44mROgDuDYp0apI+rHqUVw7vskRN8sZmy0uizGWjouswtNjHOVDDR7MMKCt9pJEVDYrdrtic47S5BiL52QyTOmGkfVh3hiTqAiDJlij70eP9f7jPyT0G+KGDQnSMLT+XxSZiYpkjCUVmgijhjhFqCiqYoY8R/s3/FghkLRApUQqZ+YyJibOEmmxcmoiFKKKZMbKx0TCa6z2GrUjiM6DohGWTUhSxiKnZMlP4sOIQTFJ"
        . "UUn0ULSXZgK8EBLlsGQO0Yy76vGYcUOcq9RRzez3iCqNTAqEUvV4Sr8uYViXYRCFQRI2LsQRk05HiheTLJsTxCTNpFkuIwh+g9aP6YOkwUfo/EatH6ny6zeolCHNGzUhyqDKdMLCRkTjKGPwUvqEVVTN4ihJeFA0RNMhlvEzlJ9jAzw3TBoHUcxLUGOinLY6srI9J0mzdqEgGzMWSrUwozzmYZGwgI9x6KyNnZGMk5Q+iayLE1qFx/ws0qdfH+U4rwENk2wAp9w6NMzwMUkOiUJQ4t0cMUIjPtoQoZA4jeRoZILDNT5CG+TQIIdGJCJkIlyMvhvTeS2iR5Z8Fjlc4xiRxS6KaNZVx+q3um3yiCR5OC5mktKyJYwR3o0b+/71n3qr/nnUZIzUyX0m6jKPD1vZUTOp2uhRbJ3Cags1wlS9rd9YdZkxhLY6/A67R7bE6rZ4zPZumusVpHaabmNIz0/q+uzSgIUdEvGQgKssGqp63Pv4DzQh"
        . "FvWSWg+jD1uogJnqoQ0tAtlTX/eVw3LeLLbYrRc31/Y/saPVYWuzm9tt8tDmmj6JH2aZuNWSEMSs1Tz1dL13i7l7k9hspT/nkOMW+uL2mu56W6+TH3Qwgc3iBbKq20a1ysbWWumoQHRscTaZpRM802S3Xn5618VdTx7dZD9aZztWZzlZa7qw3XrBSrlkIuUUs6Jx0kRpFDPtZxG/hAfMpN9CDdVI/v37rp4+tjbYC2oEYhFwDS40njjx5HZw9YN7AFy9pXffGnFYRzjaZdCPStxJZH3nri0zf/0juLogEYRE4NuhzoVTnzf+xPa5hJ6yM327t5U/+wi8PTCRgLAbvAMr5xr79r+sHvoIEjGYykE2DlMZSIch4Qd//8yHr4/USj4BHal6LKT9kSYsGn0cEjBTHgmP1Umzb74CyQgsLUBpFq7OQXEayqXVbKrxd799MBaGrAqJaP6Dd9od5n6LMEAb3U5L9M1fr3S1wEwOrhXXysXV0tSD"
        . "UgFKE6txX8PzT/15q+Xb4S4oZmAq/besArfKMJkE1X/u9Ze7PngHChm4OgMz4w8KyYfZGIxHQfFk/7B/wCEodl5BqzNGncZDVA9SWreV7hKx6O76B62NUMytLZceTU7A5CTkc7C0CPn0R7/82Tf573tVo+//vqO2xrtl0wBHtsts+aszUMzB7SUoTT0qFqA08/DaFKwU4ZvF4aYjJ9/6NUylVwtJuLcyF/Vlr3SWBy/BZKL7w7f7DvwRytOwNHcnq0xcuZTrbJnvPL/c1nhlzxOdLJaySuGqdZ7HfqBRTJSLRV1brc21cuwPb8BUClZKcHs5d/hwV/2OIUft1Muvzv3XgU92bVstZu7PFaBQSHx0oNNe63c4R3iqwynBrfJKMQelyfsB94ltW1p377p+5QKUcvBg5Wp+7ND+Vx9MF1ZnJ+DaVOhsw/s7HJ88VXf0mfrG3TtdH74LkwmYz/9tLPDxL3Z/sMV58ue7jm/f1EChoyZp2mqL"
        . "63UzAqcJktpRC9NbZz5Va5493QDTmbVy8V4y1rt3r2/z1ghncuFku03+ZKv971OJ++VpmJtPH/z0kmXTiGgZ4YnOeuvdXOzO4gyUp0N/eu8YTTfKguvDN2Bl4ruV6TvlwvF337kTjcHSPCzkvk24oRgvnG84/cLuQ5trxo4cfljMwNcluL0U+vJosaN1+WJb/vDB1jq7Wls3bXXkWbYgchqP4cexTWKXjf3SIX7X3Q6Tafh6cdkzeICjmzl+hBV7CKrVJre/tOduKvhgLgfThfiBQ2cF8yWKcZmYK89shhvTa7dmYS538aW97Vtru3bvaPv9i4+uJ9e+nb2eD5/77W8WWtpWowGYisNyZq0Uh5W5m6PD599+M3Tu9DeLxTs3F1ZvlmGxBIsLUMgsdbYdq3UMmm0hRkyIpjjLaMLGKsUh9JjpZqe0cuoIzOTWxpM3Roebfvrsaaejy+7or9v81c763wnEo5k0XJ+F2Unl009Pb6prMZn6"
        . "a629P98Bt+bul3IwER95940jJvFEfc3AZ++t3crCvZlF1f3xju0nn3n2zGsv5bvOwY3Mw5XcvckE3LjmPnm899gXd1eu3rt34861ubvFAlydh/HUjd6Lrc8+2W93+FghyLFeHNFkTcSYmR600N1bLNHX98F4ojKU+enEqRNNe587vXPn4KuvzjSeOLh718302K2p7I206j3WcOq555qe2NG6feuJnVvuqqNQLkAxf6O/q/kXe86/uHdmsANuTa4uZaGUb3rpV00vPP8fT2x7b8+Ov76zL+Xtgq+vwe3ldGdHX8Pndxcm7y+XFuPRo6/v//NTO7746dNNP3vqCxPbhqE+jolKXMLKaybMdFTARmRyeJuts96+1tsB4ylYmIHF+UpijWdBGYN87tAv99ydSK1em11bLt1KRed7OxcvtC2e/TLz6aGlK12wsgBTSSgXIalAWoWl6dVi8l42mG452bLv+Uq+5pRpz2Wlv63y81auwuK8ev5s"
        . "3+GP4eYS3FyEuanEuaaZlnPXms9cbzqefGv/kN3mEzkPjQc4o0aldGM8NkTrRpxCp4NT33oNcirMTlRy5NpMpdzUOOTSDa/su5eMPJrPw8pcJVDmczCbg0z84WDPhX177165WDHy1jwsTDycTFZuywVIBi/vf/GzWhsEXLBYgJWZiq4XYToP+fTQX/5z8OODsFz+bnZibWYCyvMwnql0GPZm/v3tTlm+hGAjDOOhCY1vww9VAe8z/NuQiA9vEtusjO+VF75uP/vQPwSz2QpoxHe7o61hez0oYSgkYS4Nc8lKxmaiEPFDe0ujmW1/cvNSy7G/e7orsVzMrXn6r546cqbeccrONZmZ0sH3wdcDqgdSQYj5ys2Nrjf3/0UWQ396DzIKzI9X7M8lIZeAZAzS0cwbr3WJ/EWtLuawBkVOE6f1CoOEeMwvGivjlukhlugTqQsWvsUpNDulNrt8WZb7RXFIlnplrs1KnbUR561Eh4UZkASPxA2b"
        . "ySsy1imTF2T6oom/ZJK6LFKPVRiw0CMWwicb3Wbiio3pdvCdTlOHU+qo5TtquQtOrt3JNtdwZ5xMi41rtbBdNVKPU+hxcAMW2i0YfRzqZZFRxvC/iNH/2aD8UmXFiFNYnMEDEuG20i4b67GwEZ5LMEyGoeMs4Zdwl4y5ZNxrMiocleRIRTRETYaIaAzzZIRlIzwflPigiQ6JaJTTxplqlaqOsLogj3kFymMi3Raj14x5TajbhLlkbEDGhkR0WMDdgtEtYm4R8wlomMOiLBZlK2Aala4smzEWiXFohEfHODRF6VO0ISpgAZNx1EwEKihEhjbmCTRNVd74TKhHRv0SGmfwNIXGWa3KaeMckuAJlaejPBMQyICIh3m9Sm/M4FVZdEMSr4pR+lEe9QtYnEPSDJJgDCqLxjg0LOBhAQ/yuJfS+2iDn0aCDKrQeII2JhkixZKaGINV+P5PCoMopFYhtRFaG+QMo7zBz+ljlD5h1KcwXRzXBRm9"
        . "W9APi3ovr4+SOtVYHSbWRcj1CqmNU5hK42EK99Gol9KFOUShqzP4xhy2MY1rFVIf5NAQj2QY/Tilz1P6HK2vsHJIgsXiHBYi9GHSECYNMRJVKCxO4SnKmKCNmiiLVygZTGGQ7x2NMGiIrSjIGQJ8RWFaH6OQMSMSI3Efi7sk44DJOCyiQQYJUzofVe2ntDEKUWlcpYgISfhJ3EciIQ6PspjCYHEKS1bosSiLR1kkwemTnC7NVpRh/l9JWpuktSpVrdC6GFXxKExVhyjdfwNn3CJwjt4pFAAAAABJRU5ErkJggg=="
    )
    WriteResource("lap-headerBirth.png",
        "iVBORw0KGgoAAAANSUhEUgAAAHEAAAAdCAIAAAASKhSmAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAADsMAAA7DAcdvqGQAABUYSURBVGhD7ZoJkCRVmceru+vI+3h519FV3dMzA8xwo+i6GyIenAMIKHIpMoCuiogauwLicAyHeMCiIijKIXKIrseuG6vriXIICLogMDM93XXlfd9V1dXdG9W5IEr3KIbGasS++EdFd9XLL/P93vd97+WXmaNYjmRYRhBpjp+cXofTAKNoCMOFSjWXL6AkxQgixXIYReM0oDmeFaVqtQpWGoIgtVqNW2koitJrNEEQGo3GC//m8/lKpTI+Pl4qlUiSZFkWx/F8Pl8oFCiKKperBA5oige0UCk3CBwgMAFDOM+VN27cmyRpkiQ5jpMkiaIoAACOk7lcHoFJmuJJgkURksABAwSeK9dqdY4TUBQFAKAoiuM4hmG8KACGo9hVhFE0"
        . "RtF8ucKKEgGY3Nh4EUEBL7CMWKtOcaxEkWxZmqRIdnysWCqi1UqDY6VcLo+hlChUGSA06jM8V85RLJeHYJwGmdHc2DhfrhCAqa+bEau18mS9PFlnBBEhSAjDaY6v1BsTExMYhgEAxsfHq9Vq9nelUuHXaPl8vlwuQxBULBanp6cpiqrX6zzPAwAkSWo0GrVajabpUqmEIAjDcMUCgqE0oHkEJnK5PMdKJEk3GtMEQeVy4yzL0jSNomipVKrVahQFJLFWKTcksQZoHoZwqITRNFOtTsIwiiAYQRA4jpdKpXq9ThAEzQCKZgiwigowgtOAAAwnlflyhWK5yel1jZn1KEJiKJVZxjGaZUSWEQHNUyQLaH5ivIQiZPYNoPlcLj9iyggiARhWlBCCLCLo5PQ6GCdwGsA4UYCRAoygJEVzPOAFwAuMIAIAWJatVquZv9A0LUlSpVLJnPelTRAECILK5TLDMBzH8TxfKpUIggAAYBgGwzCO4xRF"
        . "0TTNsqwkVXiuTBKswFeyYdSqUyiKkySN4yRBUNVqNTs282sEwTCUKhWxYgFBETIbJwAsw3DlcnXlczSd+XxekiQMwxiO5XiREVYRTgOxWkMIUqpN5sbGcRqMF0uZn6IIyXNlSaxhKMUAoVKuQyUsm29JrDFAADQviTVJrJWK6IgpJ5VhnMgmR6zWKJYbKxRLKFZEUBgnKJbLHJYVJZSkCjBSr9cRBCFJUhRFGIYzauPj48wajeM4DMNEUazVasVikV1pMAxzHJf9KklSuVzmOI4gCBTFRaGKwIQk1niuXK1O0jRTKJQgCFmJ9dGB+Xx+ZmYGAABBkCBIxQKCwARNcZJYq1YnBUEiCAqCkEqlRpJ0rVbjeV4QBAzDCoUCThIYTiLEKpJqk5lXZSMdkc0XCMDAMEoQo8krFEqlEgzDKIYRALClEpxNdqkEQ9AowliW53lxxHSiBGVWUJIqIigBmMbM+sbMepJh+XJFqFRJhoUwHCUpwAt8"
        . "eTTbxWJRFMVKpYLjOEmSU1NTlUrl91k+33K53EEHHVQoFCAImpqaoihKkiSe51cinZEkSRCEzKMZhmFZtlAoZckLRciV4KVmZjZMT8/gODk9PSMIAgzDBEFAEDQ2NsbzPEUBga9IYo2mOBTFCYJiWV4Uy4VCiWX5LAKy+JienuYE/qUemgnCcIyi6+tmEILMUiojiKPVBUanptYBwOI4uX79Ro4TxsYmqtXJRmOaJGmW5TOULMtPTBRgeMVPKZbZuGmf3Fhu/d57kQxACBynqVx+AqNIRuABz6EkQTJArFZYUSihiCRJ1Wq5UpFyudw+++yF4yiGISSJ0zS5qkSRn5gYo2mSILDNm/dBURiCill/ACgcR4vFPIJALAtomszn84DhNu61Ty43PrN+Iw1YGMEoQI9NjDemp8bzE+P5iU37bmZ5DrAMSROCJFI0wwsSywk4QVE0I0oVludKMFSdrG3eb9/cWK4+1cBJAkJghgNFqIAQ+Kqi"
        . "WKY21RgvFurrpimWyY3lSAYAnqvW6sUSPDaeRzECQXEUIxiWF6XK2Hi+UIQEsTyRL+bGJjheXPE6acQUwlC+LEEY+tzsrsHSouW5XU3148h0HSfwTddRTUMx9Md/9eQ1n7ju9Ue8CUVhFIVLpQLHMa3WvOc5lmVYluF5zqpyXXvjxvWt1vxwOJibm7Vtc2Ghn/UPQ9/3Xde1NU356U9/fP75752crGIELohlFCOeeXbHcHHZtBxV16Ikvv3OO3CSqE7WnvrN047nur5n2kYYB7bruF5g2a6mm6pmPPHkr6/75CeOOOrI3PhYZZQMah25OxgutDrtjtweDPu2760q3bZuvvWLFMs8s3NHb7iwsLzU1VTdtj530821yQZOUNVafSJfPOudW7uyajue54dLy8udrnL21nOzeUUxolCEciTDAp7DaQrwXFuRbd9TTcN0Hdv3DMd2w0A1jTBNNMsMkjju90zXue66azOgMFyyLKPfTw1DM03d"
        . "caxOp5WmsarKcRwmSZQxnZubPfDA/TVNMQyt3W72+2maxr7vdrttw9B8302SyLZN33cdx3rggZ9UaiOsnMCbtuWHgWGZI2q+d8999+IkQdKEqiuGpYdxYDmmF7iWY/thoJtGnCaGZUZJnPZ7tutc+KEPkjQlVcSkF5u2oZvawuLAdi3bdWzXmWvOLy0ve4EfJXGz3Up6qR8GN938eYIiwzgKolDRVMuxLcf+2tfvzxyfAjRBkaefeUZ2VaZtBVFoWOYxW46lAE3SFMOxFKD3xNSPI8tz24psOLasax1VCdPET4LHH3/0zDNPB4ASBE5RukHgmaYeBN5wOIjjMAg8TVNUVe50WrquOo61tDScnm50u+04Di3LiKJAljvLy4vD4SAMfUXpapqiaYrjWMPhIAi8az5+baVWHc9P7Ni1M+mlab8XRKEfBmsxDePI8dyuIluOreqarCpxmoRxNNecf9tpp45N5HRTC+PAC1xVV2bndrm+t7i8"
        . "ZFimbhrtbsf1Pcdz036vN+h/9qbPFUrFdrfjeK4fBmm/54fB7XfeQQEawVCpUuZF4dx3ndcb9B3P/UNMAQEEpq127MBRLc30LDtwTM9SLS1IQ8VUTc9STNUOnLnO/OLiwve+/12KxuqNSrM1azu64xpJGrQ7c7ajtztzaS/0A1vVOv1BvLjU78rNTZs3ttq7o9hTtU4QOp5v7Z7b0e7MqVon69YfxPPNXe3OXBA6Dz3yoFgWEAxudZoLiwM/9AxLj9PonvvuxknspUxt19JNLUpCzVBt19IM1fWdZns+SsJvfeebG/feMDu3q9me90NPN7U4jeZbc0HkryQNK+nFstp1PDuMg9m5XZ+6/pOcwCqabNqG7Vpe4CqafN/9X6vUqjhJcAKPYOjpZ55h2laz3doD01EaXpXpo08+9r4Lz//Yldtu/tItumOkw54beb3Ffn8QK2q73qiIEttq77Yd3fOtIHSGi70f/fj7Rx/zpi3HHXXSycef"
        . "dPLxp7ztpL97zSuP3XJkvVHJWBumEkau51tbz3kHDXDAEJs2b/zMZ6+PYm+42MtM7ZzdwfKMWBZktZv2kwxTlIRrMX38icfe/4HzL7ti2xduvcW0jf5Czw+9wbAfJeHu+dn9D9zvLaec/IpDD3njEW847oQtN9x4/Uq6MP1wlI53z8+e8fbTD3/D617/xsOPO2HLoa9+ZREqdOS2rHY1Q/VDL4j8T99wPc2AfLFAARrFsa3nnuMF/p79dE2mn/vCTRRHc2UepbCrrrt6vttsyq0gDS1bixP/sNf9PUmhqtbxAzuMXNvRm63Zz9/8GZajYKSA4RAN8HqjgqDFYmmcYUlZaQWho+ndJA2C0Dn1tLewHIVipXKF33bZJbLSimJPN2TL1p7b+axYFlieefqZp2zXSvtJEPmOZ6/F9PO33ARYWpB4nMSu+fjVrU6z3W1FSThcWphvzb3i0EMICkdxhGYoQeK3X31lnEay2g3jYDDsu76z3wH7"
        . "YgRKM1RuPAchpSJU0AzVtI3MuB96//Gf3z35rScddvhrD3/D6179mldtu/xjru8EkW/aRhD5hqUfs+VoCpAkTTAc+ANMv3j7rTQPUArLjee2f/yq3mLfTwI38vzA7vWjE086jiAR01LDyE3SwHb04WJveXnBsrVeP3JcQ1ZaC8N0eXnh0FcdDBhC07uZkjQII/cXjz74jX+979vf+cb3vv/dZmu2P4gd13A9s9ePLr/yMhRHylVpdm6XZqhe4GYBvhbTL912K8MBnMRyY7mrr71qMOyHceCHXpxGhqWf/NaTIKTEcIAXORRHLrn0Ytd3OnJbM1TNUBVNrk9NQkgpO6NUEaWKaLtWnEZxGtmuperKYNjftXunbmr9hZ6iyZqhLiwOWp3mGkzJPTG9/at3cGWeZKkjtxz10GMPu5E329rdUtpR7ClqOyOlG7If2HHie75l2Zrt6GkvjBM/TnzdkGWl1e7MHfqqgzEcUtS27ei9fuQHdrsz"
        . "5we2ZWua3u3KzSB04sR3XKMrNx9+5Gf7HbBpbCJXnZRs17BdQ1bbuql5gbsW0zvvuk2QWJohjj72iEcefdAPnbnm7o7c9kPPcszDDn/t2ESuCBUYDgCW/vQNn0p6cRD5ru9Yjul49t6b9hIknhNYwNIojlCAnG/NOZ6d9pM4jZJenNkxLN3xbN3UshUvSsI9MhWYVZmanjXfbbqR19G6hmu21U6QhmEc6Kby+C8fwXCI4+mu3HRcI4q9IHSSNNANudePZKXlB3YUe65n+oG9YeP0upm6rLQ0vbswTG1Hz/JmFHtR7IWRG4SObshZUv7Fow8e+upDKIBDSKEjN6PEd33L8ew9MLVdo9WZ80NHVtuWo3eVUeCvXKf20CMPjk3kaIaqT01KFRFCSp+6/pNB5GeOH6dRb5Bu3HsDTmIwCvEix3CgPjXZkduKJuumlq2N7W4riPxsAvzQ0wy1q3Rc31mTKWDpFaYYEOi22rIDS7WUjGlvkHaV"
        . "zuLy0HLMbK1I+8lK4DQPO/wf6lNVGC125KbtGkHkKlpnvjU7XOq3u/PDpb7rW63OXBh7Hbm5eb+9URyS1bZpa0vLC8327t4g7shN17cyN1xY7OmmkhEJInf3/M6ZDVMQUlD1bpwGmiGbtqabyj333YWTCEljqt41LDWMPcvRvcBOFtK22llYHhquGQ8S07PiQWIHTluR33jUkWK1gpIEShKsKACeu3jbJaZteIFtWKoX2K5vTa2bpBmCAjgFcIJCWZ7uKq3MuO2Oes41dy0uD4LINSw1iEZT2FVaXmCbtpZ9ecyWIymAkzTGcNQLTOlVmSqaHKdRsz2fuUlvkPYG6S8ee+T8C95Tn6oClsxcyfWtMPayE/zkgR++451nnPfure/6x3PeufXtF1z4vrPOPpPlaanCB5Erq20vsJvt3a3O3Ac/fAGMFjECnp6pX7F9m+Xow6V+ELlB5PYG8Xnv3gpYstWZyy7d8cwo8ddi2tXlsBfNdeYt"
        . "33ZCN1lIk4X04ccfed8HLli3cQNKEjCOoSTBSSLNsZdeftnLZRqngay2NUP2ArvdnTcstTeIMxfZA9PVYz/L9Jn/G5Zu2oasdu+6+yssz+SLExQgcRLLoiBOoyDyl5YXv3DrLQwHCArPPnmRI2kCsDTNUKZtdJVOlISDYb+/0HvbaadMNmo4iY3nx0459a2WY2Y7xI7c9gL3qmu2szzT7raSXhzGQbZbXCv2s5VTs/WwF2m2rjtGR+veec9XAD+67YYwFKcplCSy2sUVV1+1wtQ1LN0LXNd3ptY1aGbEggIkQeEsz3SVTmY826LecOP1MxvW4SSWbS3ee/57DEu3HPMPxv4qTB9/4rGLP3rRk79+wvUd13eyDfOzO5456JADc+O5clXiRU5Wu6Zt9AZplISKJn/1nruOO2HLiSe/+YQTjz/62KOOf/NxJ5785tPOOBVCSh257fpOlIS6qTXb82ed/Q6cxCq18oa91n/4nz5k2kb2U3+h"
        . "53j2BRe+n6SJuebuLDNajqkZ6lpMH33ysY9cetEv//sJO3Cy6w970W92PnPAIQdPlIqA5zhJREmCADQrCtuvveblMr3v/nsrtTKMQuWqVIQK577rnDAOsv3Wy2Z63/33IhicDTi7sRsM+2k/ueHG62EUqtTKgsQrmqxocm+QeoG7uDxM+0mr08wmIJtML3CTXnzAQfs7np2h0U1taXmx3W1lC2i727Ic0/UdP/SyJDMY9o8+9igKkDt2PadosmHpURL6obcW03u+fi+Ewx/85w/pjuEEvqxrveFC3O99+sZ/wSgS8NyoPknRWQXvsu1XvlymX7rt1hGpsRxJExBSevtZZ2Zj+VOYfvvfvpUby1UnK7959ulsG6EZqqx2n37mqc37baIASTOUqiuy2o3TyHLM2bldqq4omuz6jqorWd7QTU3RZJImNEPN7giz1dMPPUWTM46DYb8jt9N+0l/ozbfmfvCj/6pOVrKxZXuXKAkNS1+L6Tf/"
        . "/VujuKlXnnruactzsypaR1V+9fRT+x98UBGBKZbJHrLRHH/JtstMe0Tqj2d62x1fbkzXCQqXKmKtXj3nvK2aoTqevQZTeoXpi2soL2J6191fKcHF3Fju4o9e5Hh2f6FnOWbSiw3L/MjFF62UMyjN0HXT8MPA8Ua1jKx4kfRSy7GzKpHre0kv3bTv5qSXRkmc9FLX97zAN22rN+hbjq1oquO5iqb6YeD63gM//9nRxx5TKBUByzie6wW+7Tpe4Muq8nwNhVJ1zbDMMI4sx/YC/867v1qAodxY7iMfvcTy3HRhYDh21Etl3bjo0o/lC6VR3YWkcYIiSHrbZVesMPUNy/QC3/W9qXXTo4dUgM7KTizPdRU5M56d+su331arT04U8hOFPEGRp51xumboURKveW+6Z6acwFYnK4LEd5WO7Vq7du9cXB46nvvAz3/GCTzNAMMyLcd2fS+MI900VF2zHDtKYs3QM1K9Qd+wzP0O2D+rGGX0h0uL"
        . "QRTarpNd/eLyUpwmP/jRD6+8avuBBx+E4hjLcxSgVV3LCm5REodxtAemjMCXJ2ucJLYV2XSdHbtnF5aXNMt+4KGHUYygaIakRo/2UIy4cvvVpjUi9cczve2O2ycb9ezU5Wrl7HO2ZrXHPTGlWGZVjXCvptHpaeavRwSgX6TfPgf93W7c8/r9w//s+pOYvsTK/61WCP7xTP/iWF9g+sKrA3tmSo42mzRDU9xfiVZ9WP/88EYEX3rIX1oZ0xe/jvE3x3QVrH9tTH9LFvyv/raYcgR4cZi/0JMfvS9EjvRSI39e5cDvBP7/M/0z6H8AQtOhg/QE+GkAAAAASUVORK5CYII="
    )
    WriteResource("birthBtn.png",
        "iVBORw0KGgoAAAANSUhEUgAAAGkAAAAXCAYAAAAIqmGLAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAAEnMAABJzAYwiuQcAAATISURBVGhDxZn5TxNBFMf5A6DQUsCW+ygUqqWl0qJCNARv8YREATUeaAAtogaUYgweoMREEu+/dszbi9l5b2Zn2wV++KQw897b9+a7c+xu1Z+NAhP5+24Etf0pYTtf/QZE3KDRyoO3DTgn6vpUmwNcX5FDqcCq9AIFw19VMpWwn7kHFduOA78+Y+6JhCAGVBqcsD1UhHy4vP9Rq4Qn5fgEh0IkH0jFU9l5TPMykc9WWbtPdGut1IcDibSzkmPV1dVKGqO1bKCngd2d7GW/3uYd36fTSWSrYndtmHW21qN2npqaatbUUMsK6Rh78yjtypXyhZj+akiwX+tmDTcmOpGdF6sPj5F5fF8dduU6XmhFNi/mUqw0n0bthcEYIRK3XuoU"
        . "yJPtb2I/LaH2QySeUE0NW55NBSISj11DWSI9kIi0ZolkjW3lIvmcSSK3znUdiEhAR0skcJEAqKEskWQzyRYpsJlkI5lJ4boQS3Y1sL6uKKuPhFB/85Ew+12iRUp0RI0EKX68zaMC2+IRNj/VZwBLUbypDsX8upLzLZJODctzKXZxrN0BchftYNk1+kdNPhezZB4ukUoKkR77FUkyk6A4vp8qcrs4RIp0+XS7ZOM0N3KxQP5awPVxfHd/fJYlfQGZSDo1bC0Pua49cQIPbHF2ANVC5aE7kzaeDKL2E5m4y9e3SADcjaLNu6eDcpEMP/p0JRbIXws23+xAk6sfZsSPN+YeKPoCOiKpauBtKhHpzqUeNjeZYHNXEsZvKtGIbECk9wsZ1D6Wa3bFRw+zsgLttxA7K8fJu3DnZY4USYZ9UqMKVHH+VJtycHbX8tIabD/ZTPr60lxGbTxFssaMykMHEOnDUha1n8m3uPKoEpciqsBIOGQcV5Pd"
        . "DWRx0A6++y1StL6WfXpuLnUyX9lMsmvo96iBRyqS8NaAykMHEGmrOITa4boukWDD9xJJBRyLX98/eiAiAbHGOrZt7R2Ur0wkFXwN/OBLRRLEpPLQAUT68gKLxK8Whkg6M0kG7A9PppKOLyVSazzMcqkjiM3FDFkgnKjg7gI2FzJsJBNHMa+Nd5K+gF+RnBqIw41apL09lspDBxDp2yuc6+XTHa48KhIJBOCfrCmR9g4ONGKB4gY/P4Vjjh03N1bRF/ArEtSwK7wdsKlEJN3T3c/1vBGTZ3Nxb0kHtESCgYMTVT4dQ33T57sdX0ok13PSiPdzUntzxIgDPLzRRz6rXBg1hRd9AZlIujV4L3fWGw+PPUlXJFi6711NcPSypdv9rnx8HcE35vGZHh4C4W6AfkokFeW8cQBW7poDRfmqRDJqIJ5LnBqEG5YWCWaS++UwlYeuSBBPbIcDDu+rL5JVQDrpfm4B7H3pIETij6eUr5dIshogd3Es"
        . "zp5sQ3bFGWu5M8aDfiAHDkckq//5DA5azhEc0BUpGgmxY72N7NHNPtf3IMpXRySqBjiai2NBziRbJOuzCEDlsa8iyd4M6CPxJ05P0naqLQh04oKNbSf+HhKcSJV/hDPfSujGIOz4ARKRtXvhy4/IiadkzR7x6y55DY9YPmyJmcRBXjwAyokr+oj/I4jBtP3Em8H5m7BHcDaeOQj2FGQebrBIEkMlfnxktrL2SvqcfmugVLZUH9V2CPwHoa/cM8pB0OEAAAAASUVORK5CYII="
    )
    WriteResource("birthModal.png",
        "iVBORw0KGgoAAAANSUhEUgAAAJoAAAAiCAYAAACnZsAPAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAAEnMAABJzAYwiuQcAAAckSURBVHhezZv5cxRVEMf5A7JLsgkEEhLCkXDIkWACScACDw5LBLE8S0WkREuEEjklIEEOtQpKDrVQtETQ/3Os3qSl831XvzdvlvzwqWy/7tfT0/PdOd5sFvz7/fbCxT+WMZ8/ZNsIxYT8IcrO1+Qo6w8RO98WbxsLIefgfLQR9C/wOUPExmvmoD9k+6DYmHgXoRwuP4+jH20k5A9hm28by+kPkV1otjGfP9aOAeeibUPGaOJtcWgjZf2hONu4bSynP8QcobUCLDjWbiWp2w7NK+vHOIxH24YmJjXeVpdTaDGJY8C8IdtHTKwLXw6XzzXu8odsBP1oI+jX2DgWAuPZxnHbGNnOS6frc1lCuWL8odhWEaoj1h+yEfTbbBxDYv1o"
        . "h3wLbAfupfG+oq2tTU29XiuWLG4vhtd1Fx/sHyx+u7zN2FBKXhuHDw4l52p01IuBZY1i19ZlxYWjG60N8eUdH+5Rxdnw9YjrwDll+PniVm+NE2JfZA3ExqHFRjxz6OUVzZgfvtpi+CS3zozOyW89o/kK1NDVubA4/4l5IMvmJT4uITRkfHNP8ef0uLpGPji0X744Ddwj2XeMKcO8FhrjK1BLrdZWfPn++ux5cwqNGN+8VF2jPDi+OC3UoxOiR+gvQ0ho8uyM5BIai5f+ViY0gr61tMM58+YWGnHx002qGnMLjaAe3Z/tEfrKEBJaK85oVqHJDfkKjGX/roGseasQ2p7JflWNVQiN4B7heBnmg9Bk7ugzGt1Qr+hrNOnvbRT1Ws2IkSxb2qG691ve2yj27xwoXts50Pzr4tJnm4O5SIzUCIZu/NevXmTEMeTT7LtWaKk9envvKgMSIcZL9mzvN+YQdO/pq7GM0Cg2RmhEtNCwQHp62rSm"
        . "24iT3Dk3ps6LDxAufLlOH95g5LpxcsSIY1b2d6ryaoUm46gGbY9s+373wlhRs8QzN0+OGPM0X2w8jjFCo5gfTz1v+CS3z2YWGkFnDIyTXP1iWJ0Xm+bCl0sKjfPduzBmxDHUWE1evoGmnL44FBr91fTItu9Ud6zQNPtiO45MSGi0vVun/UKjLwjno/gsQgudRvkxPjavD18um9De2bvKiGP27dDdo2nX0WxC0/YISRGa5oxGDyFrVy6yQpd+jGf4jPbTuVHDJ/ll6ulDYDahnfrwOSNOcuXz8H2VBjpYmhrpfk82rndJhxEj4fpCeVMvnTE9QtFohIbzNEJLhc9o9z1XCOLBt3MXpEsJ7e/rk8V3x4ebN70Yx9Ba0e+zG/Xl1aAVWgyvTPQl7bs27lFkj+RZmNAKTVK10Cj3r1NbDZ/k4fTEnHqihRbL2ManC6Jl8+YWWvei9uaB1O67VmixyB6lntEkLNacNTJ8RqMHHPRJ/ro2Oaee"
        . "SoVGj/X0bc6VN7fQiM6OenHp2LNbsKUeXRU9ShEazsldo4TPaLR8gj7J45tP66hcaIcPDGbNW4XQiM5GvXh4Zeadpy9vFULDHqFoUoTWikvno2sTho9ZWK8VT1xCk8WWLZAaQ095cudDeemXDaMblnjh9bhQrq9nnzqZP6bHi49eHzTiJMfeWhvMS0LLdRBdPULRVLWOlgoL7cmNScPH0FXiCdRTyRlt98TMcgE2wJfX9jTrw5eLlzeQnu52I5bhBvry5hSaq0dopwiN8dXI/aa5PJ//htbROD89zVNPkVXLO+1Cw0J9BXY16sXQiq7m5QZ9DDXG1gBf3iqEJptI30BaO8JY5tUXlgfzaoWW2iNZL1O10CSxQpPzsAbcr+gzGhdIL22poehndmzpNTbuy8vvOn3Qe9DLinedRw+tKW6fGW1C79yunxhpnkEwTvLuvpnLmC+vVmhleoQHSHOPJudr+132jPbg8rbmQ5QL8sv9SBIaF3Tg"
        . "RfcLX3qauveNfulASxW/3iCmZn8q5MsbKzRNj+5CjyStFhqjEdrZIxsMn+T80blvOkoJ7c65UW8T3ty9Up1XSxVCo593P74xs+7jy5sitNgeSVKFFltjjNDeaKXQZCzZGMPQgugjsXDny6slt9Dot/y519FieyQXNwl5KUsVGhGqEQXGc31Ca+kZTcZOHdtkxEiOv7dOlVdLTqHRQaZfVaTsuzYutkeEFIBGaDbBaGqUgpbzQkKj+JYLjVg90GXEMdofFWopI7T2hbXm4ze98jlycOj/RdqUfdfGxfaIkAde89SJ29JeOlOERpdOjdDwv8ysC7Y22zVWxo/2s6DVNWi2F4qJ9bsEpUXOs+WgsVBMstDQj7aGlDllKbvNsvMRWz7bmBz3HQfXmA1XntB89JONY0iU0Hx+tG1gTMiej2CNaMeSMj92jktEms8hKNYWj/ms92gacAO2jSGhGJffNZ6D2NwYj3YsOB9tG5oYV7zrM4I+3zy0"
        . "cYw+W19BuYLR74p1jcXa8wGsKWTHkjI/dg7Gs+0ax882G33ox1z/AZiGElyfBPutAAAAAElFTkSuQmCC"
    )
    WriteResource("birthYes.png",
        "iVBORw0KGgoAAAANSUhEUgAAAKoAAAAgCAYAAACCXeM8AAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAAEnMAABJzAYwiuQcAAAhqSURBVHhe7Zv5cxRFFMf5A7Kb+yL3RRICbAiEkE1IAjkFLDmLIiAKiICACEoh9xEuwZKjggIC4T4C5YVnKZYHioqKgv9PW99JOvR0z7zuCVvl7jo/fH7YnddvZrq/0/Pe654R/9zuYj4+0c4I+Q8fn2jEF6pPTOAL1Scm8IXqExN4EupX77Wwva+E2IKuYlYzOpOV5KeyjLREFgwGWHpaovW7uTaHrZhXzk5tn8T+vN6h+BD56UIbO7Cums3rKGY1VVksNzuZJScFLX+Z6YmssiSddYTz2OtLqtiHR6co7UXmthexhIQEharSdPbHNefruHogrNiL3D09VevfC7hXyk9nQ/6wz5eYGLD6r7FmJHvjhSp2r69VuV+d3wVdJeyx"
        . "QxsR9GXeyGSlLad3a63N/taRRrZxSRXrasy3xjM7I8m61tSUICvISbGuF3q5/Xajci4RI6FePxS2OjEYUC+MAmL77uw0xd8P51vZohmlLDkpoLShqAtlsysHwoo/QA3AstmjFHsQT0KVQd9jspDvmfKblBhg3wj37MSe1SGlnQgX6qcnmqzJTD5O0R7OY3fPOJ+fFOqj/k72anelZ4GKfH2qxeaz/0gjK8xNUexMwbVgxpCvlRqAQCCBXdpXr7SJZ6EC9NXhDTXG/QSWz3F+qAH0UFGcprQR4UI9ubVWOWZCaUGq48NCChWznuzIK6JQvzzZwkZmJik2w2HXqnG2a9UNQFlhGvvtSrutTbwLFWBm/VaYpXR+01MTrZBM7CfOsU0TWcChjcjTChW0Ts5VQhBXoe5aRU/xpohCbZqQoxwfLinJQfbFyeYh37oBAN0zSm33+H8QKlg6q8yT3/WLRtv6iVM7JkuxlYmEUMGd4022czsKFTNP"
        . "pGY+LtQLPZO1T6NXFj5T4mkAwJmddUNtIiXUipI0tnZhpRYkDJQfU6GmpQRZeXGaBV6VSD5lG5GivBT2qF/vl4Oxf3DV/vbp22s2fm5CxcSCkA/JFEIxuZ3M7tUh2/kdhfrm8jFKQxl01rMthVa8iEoAXsUbnh/N5rQVsfKiJ3EMF+r8jmLFhwjiKWSGyBA3LxvDFs8s1T4suIaHNwYyepMBAOisnwdfbZESqigwHaZ+TO0AMvxwdbZiJ4KwS+dXZNuKsbZzTKvLVWycEIWKZAqCw5vv8a0nvn4838pefK5MaSuyrrvSdn5HoaJkIDcUmdlc4BrHcD7vbbZOhgwfv/FUy344yDYv9ajJDs4RqqAzR8zUsDUdAICHCTFQvAgVIMOnZrwr+weqJZRfkeL8VPbwRqfV5oN3pijH3eBCxVtZFKcMfFNVHzlhVoSKOhnlYOyoDPbXzYEbMAVPPDXdd093r9+d3VWn2IvseHkgqTIdAM7xzRPj"
        . "SqgQEyXUd7cNlKoovzIH14+32sxuNW8j11HdwCREVZMOb7RXKxShov4lNxLZudKebZvQf7iB7ESIRm7DwZOHArHchsNrpF4GAKA43ruFDvhNhWrC9+cG6smUn6cR6tFNE8g+vjj4xqL8ymCxBIs8uhhYxESomAypUALjjfBAbKMIVTfL4LjcRsf5PXQgjtULuY0IEga5DQerKbDxMgAclKzk/0RiQah4kK8dDFuJlWzHwcx1r28gVKP8OhGqyFD+o9AJFQKcHKLj6VXzK5R2ilBP75ikNBT5+Ji9bGCCLn66c4L2WVWWrrThzGottGy8DoAJ0SpUr0yte1KXjKRfJyihopCPConcRgQ1VJ4giyhCvby/Xmkscv1Qg+JEx7nd9IyqW+elZ9Riy4YaACRyVIzsRjwIFa9tLIFH2q8bbkK9f6nNWuuX7UVQ9XHbH6II9ZPjdIwq17dMuPEWHaOeeIoYdeksfYwKASCWlf/XEQ9CRalP7E/K"
        . "L8IH3QOtmxHdhIpFB9lWZOX8cvaIqBIoQkWhF+Ui2RFnXLn3rB9xCdUBKNy7Zf3v76Szfl7vowYAAvj9Wof2iZYxFSpmbByn+OWyPkaMpFDR33ItUucX5wfy/yI9a6uV/0TchErt79j6kr1m64QiVBAeT9dRcTO8PuoGZpAty8cOFfwLcty3huHB4HU+kfsX9XVUrJjAVjcAsMErkCqJyJgK1SkLd8PUD2VnAg+JZCi/OD92p8n/c/BAPrjaQU46TkJFPdWtDeq1sr0TjkLF60J2KIN9o9ObCqyVJKxMISRAkRaz4/jKzKELQ30PPqkOAni9IzHCDImtZCvmlrN8Yt8jwJ5GHtNQ/kUBIKOUj7sRrULFHmC82bAHWD7GQf87VVMovzg/3mz1LqtcmPn+vtnpKjrgJlQk1E6gYiHbO+EoVKwq5GTRy5emcKH2aUpUw4GXpoBuALgdMspxo8xKLtEqVG6HXVEQrXycM6OpwPP5IVR5nR5g"
        . "jf7Xy+3DEiquE+PvxgNpV5sTjkIFe9fQsYgpXKigQRNSeAEz+me9ZrunZCGhykDF4ZxoFyqgkkRk/PLeTp1fCBUzoFwSxKYatB+OUHU78USNuOEqVKDbOGCCeBEQFp5M2WY4bB9cOuXoBkC+N2wIl+1kYkGo2GwSDKo2nNUL7MVznV+e1CKpxtI3hyfQUSlUlAsQg1LlIR3yRaBURX1zowOd9Npidb+kbgBke3S87lOJWBAq6CIydYRwYm1S59et+sKJSqFy8PkI4h0va74A9k6rTviOCvGl1wdgQlXW0G4pGd0AyPbgo6NTyA04sSJU3YLKocHNJSZ+Y1qoHHx4tW9ttZXZ46tRlBaQeaLkg72hqJVhHRefsOBbHbcvITmor/asqWZz24qsSgH2nyJ2hMCRJKAA3VafZ82gutUr3QDI9hxUKmR7TqwIFWBXm2zHwQPOt9zp/MaFUH18/it8ofrEBL5QfWICX6g+McG/TmDWXioAoyAA"
        . "AAAASUVORK5CYII="
    )
    WriteResource("closeAd.png",
        "iVBORw0KGgoAAAANSUhEUgAAABkAAAAZCAYAAADE6YVjAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAAEnMAABJzAYwiuQcAAALOSURBVEhLrZbbSxRhGMbnP2k9nzXPJWlJlpXRwSNaSqGmqURZiNZ9UdqthAm2dSFJWGqY21o36mLYjaGBga5diMHmnXv9xG/IWGd23YV24eHjfd/nMDPfx8wa35aXdauzS2lJyYo75Iga8MMXf+NGc4uyM7MU74ixEf8H+OGLv1FUUKiEmFgbKRrAF38jOT7hX5P01MQkXaw4r4KcXJvoIMBHhz7wqeBvBBJ5jhXlZzQ89FxdNztUmJtnMwsGePDRobfu776QI/kFeto/oF/b2/q6tKR73d3mlVhNA8EcHnx06PEJGZIUF29e1SunU+vr6/qyuKi+nh6bcSCYw4OPDj0+IUNMOBy6cK5CzpERra6syDM/r7u37ygjJXUfj5o+"
        . "c3jw0aG3etpD/qK2qlovXzj1Y21Nix6POtvblZ+dY85Yqekzhwff6hE2BFRduqzXo6Py+Xyan5tTW0urThwrNldq+szhWbURh4DysjJNTUzIv7srz8KC3oyNmSs1feZWjRVhQziOZ0+d1tvxcXk3NrSzs2Ou1PStxzUYwoaA9OQUDQ8NaWtrS/xYqelbucEQNuRweoYaGxo063abm/xzc9Ncqekzt2qsODCEK62vrdMnt1u/fT69n5zSs8FBc6WmzzzcHR0Y0ljfILfLJb/fr48ul2oqK809YKWmzxyeVRtRSPO165qamJTX6zWN6qprlJWWbs5Yqekzhwff6hEyhDdo05Wrejc+ru+rq5qZntb1pibbKaKmzxwefHTBvkv7QnhNl58sMwVsruvDjDra2myiQDCHBx8denxChhTm5evxw0fmCfo8O6v21labaTDAg48OPT4hQ3htFx8t0sCT/ohOzR72TiE69NbPg5EScGs8TwilJccj"
        . "Ov+BgI8OfeC+4G+UFpcoMTbOJooG8MXfuN/ba95itP9M4Icv/gYvuwd9fcrOyIxaED744Yv/H9CGSwR1ieSoAAAAAElFTkSuQmCC"
    )
    WriteResource("closeBirth.png",
        "iVBORw0KGgoAAAANSUhEUgAAAEMAAAAWCAYAAACbiSE3AAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAAEnMAABJzAYwiuQcAAAOJSURBVFhH7Zf5TxNREMf5wwwaD8QAhkNECfgTeKGcQQGNAh6AGEXwB0GCUYgJSqJiFIwCiUJAhdKDXvSEwra7Pf+DMfNKm+2bh6Glv9EfPtlk38x7s9+dnZnNWjlxCDJEyeJvHGQyYqjIiKEiI4YKoRjaolywP+kCaeYr+G0mCPk8EAnJEPJtgmJYgY3xUTDWVIG+shQiEX8CjoFesh+P7nwhOIcGwLf4EwJOK4SVbXYGniXNTrOzVwuOC/1cr4dAXlmE4LYLwkEf80U/768ZcL8ZBl1pAbP1fJ4gse2GtiSP+RAx1jtvQUjaIA48no/vUhLD1tPJHoD340GRjNer437G2ovRlyKwVWOqv5weMaztrRAJK8RYRCpimG/U7Xl/"
        . "JLjlAn15EfNVDBqyLiItYmjyjkLQbSOGSMBpYampmLQQ8m6ye6mIIf9dIPbhgBeUNQ34rWtCodyjw7Caf4zcx0/D0dcN6/dvg6Ovh326inEVjHWXhGJgNppv1gvR5B5JFMPS2gCRMHegxQCG6kryUIaqCvYGkhFDV3aa2OIDYR2I2eCevCABu5kFizWL98VM1hadImchRAy/BOsP7hAwrphPXAzn4AAJ1tLWSA5Rk4wYWHB5W+eLfmLnnZ9NtAsrsJKTDdLMFPGPrWPGYZZgdsf24cXYDXNzbdwnLoZ7bIQYGi6UkWDVJCOGuaWe2Nq62omdZ/I9sdMW54GuNJ91H35NjX99DfQVJdF99iMGtjpi2FJPglWTjBjGa6LMeEbssEUm2IUV0Jw8HF83NVwBz4dxCG46yH7I9vcvzG5fYljamsQ1o6qCBKyvPJN8zThXSGz9NiPozkbnAgRbKV8bsHjjWqzix8nJBlPjVVL0cSzAdV6MkLxF"
        . "YuLZUzfBYiX/mQdFtwzBDTu7tz09KRRja+oT2Lo7CCigvLxI7LHKK6u/o61T1E3GRlh8mAmyZglcrwZZB8F6hjMLnyG4n0gM1k2aa4WQboJY77YIAxKxmxi7gcMctrG97o/glKkvL46K4XGSdRE4NYvE+B9kzogL0tHGguAdeFIRA/e3PbqX0gS6FzFwVokNaWkRA9EW5oL98UOQfuz8m8hb7I3iVTHpWAEzNdWkJAbC/k1ePgff0s6/iV9ie+NMIc19A8fTbvJvgum8OfGWDX8Bh5kJigMbfrbehTlw9Pcm+KRNjINKRgwVGTFUZMRQ8Q8oQmD31GMBBAAAAABJRU5ErkJggg=="
    )
    WriteResource("endDot.png",
        "iVBORw0KGgoAAAANSUhEUgAAAAoAAAAJCAYAAAALpr0TAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAAEnMAABJzAYwiuQcAAABpSURBVChTjZCxCUAhDEQzWXpHyDQ29u5hL45ka29xnwQUMQg/8OC4e1WIiPALEcEixohaq6H53CjnDKW1hvu0W/sWxxi3Z50TX+fE3vvtWOfEUgrmnFvSrN0WmRmLEAJSSobmcyP3rwcfV2PmxUXqX7kAAAAASUVORK5CYII="
    )
    WriteResource("headerBirth.png",
        "iVBORw0KGgoAAAANSUhEUgAAAJUAAAAfCAYAAADuiY/xAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAAEnMAABJzAYwiuQcAAATfSURBVHhe7ZvZT1VHHMf5E4qgWBQ1VllqFYhRFo0+1KotT/pgQS2Y4NKiUQs+tU2tYl8ady3KVjfEmpqiuCVoYtxARFQIWyI2LAGsBeN/MM3vNHMzd2bOmd+cBe255+HzAPM9d76/33xz75xz50ZFT4ghGD4ICEASxYcnCFKAU4RQ8YKAAF1CoeIHAgLsEhaqI0cPkbdv/9FiZGSQtLc/JbUXashXBfkkduIkYRLg6LHDwrV2yMjMtO31zZu/SV9fL3nw4C45eHA/mb9ggeAT43XK1ASUTgamX/w1Tmhrb0V5pTXxZC9eLGhZincVC9dEsX/YWSie5seNJC09XZhIVRQWJ6HigZDtLd2j7dVJqHhk/eI1TvBFqID+/pckMzs7"
        . "bCJVUVjcDBVl908/anl1M1QA3y9+3Am+CRXQ2HiPxE6KC722qigsXoTq9eshkjLnE7RXt0MFQL8mxk02Xpcfc4KvQgUUbipELxQWL0IFFJd8i/bqRaiAjZv/6xf/fye896Hq6monnZ1tBkNDfcI4z591f6AXqrziBCkrO64kKSVF6fXq1ctkydKlIT5bvpx8/8N3ZGzslaClVFaVo71iQ2W3X/t+LpUyPDwgXEOBzT+vB0p2laC8vrNQTU2YFnZxwYYCQcMCdzpUa7coM6y81tScEfTA+dpzgpZy8WJtSIf1itVRdPol48WLbuEaSn19naBn0fVKGfdQAQ23bgo6loTpMxwVZYaVV7NQHTt+RNBSTpaXhXRYr1gdC7ZfMiImVGfOnhJ0LPPS0hwVZYaVV1moEpOTjY8jXkvZsXN7SIv1itWxYPslw8tQPWp+SJqa7gs8e9YiaFk8CRU8SOR1LDM/moUqSgXsS7BeBwZehjWmpaXJuMPj"
        . "dRTYq8xKTEQvgJNQYfslw8tQ2cXVUMEilO7bK2hYeno6XCtKJ1S6FG39RmsB7IRKt18yfBkqXfYf+MW1orwKVUPDDTI5forWAmBDpQvbLxkRHyr4jk3nI0WFV6ECOjqeh31VovLqRaigX7OTkoQFYonoUI2OvSJf5OS4WpSXoQIetzSR6JhYlFe3QyXrl4yIDdXg4F9kTe6XwkSqoq5dv2I0xozq3yrDXs/KK3/3BycBMrOylJvkFZ+vRHl1M1Rm/ZIRsaHKW5snTIIpSnanZIWVVz5UFDhqwmtZtny9xdBhvap0GHLzcgWfZngZKrP+e/6c6smTR6S72/xZDwD7k7gP44WJ7BZlhpVXs1AVbSsStCy0QVivKp2TfsnwZajoI4Xq6kphjAUWj59IVVTZiV8NjQp4iKnyWnf5knEAj7IwI4OsW7/OuGXntSz5Bfkor9hQUZ2dfsnwdajmpqZafjnb2toc2vRii8Li1SkFIOXjOSivuqGC"
        . "fo2OjgjjFFm/ZPg6VMCF388L4yyrVq/WKgqLV6HSOVGhGyoAjg/z4yx8v2T4PlSfLlsmjLNcv1GvVRQWL0LV29tjvJtgvdoJFaZfqncr34cKuHPntqBhYY/IqorC4nao4MQl/wMIlVc7ocL0K2vRojA9T0SECja/vIalqqoCXRQWp6EaGu4nz9taydlzp43b+RjJr1lUXu2GSqdfMv6XoQowIVryP8zYeGqsxsZZE4QKUDRp3DVuYTWX1ZiORkJkhsqqWVZjbmt8SmSGKsBT/gXKOW74JTJgTgAAAABJRU5ErkJggg=="
    )
    WriteResource("nextAd.png",
        "iVBORw0KGgoAAAANSUhEUgAAAGwAAAAVCAYAAACjSwvEAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAAEnMAABJzAYwiuQcAAAQLSURBVGhD7ZhnUxUxFIb9TXZUkCYgAgICKqgoRYqCoAiIgBSlCEhHsf/TdZ6dyZ3cc5LdwN0PMnM/PF9yymbzppzk3PnLN6IiZ4dzsqHI/01OsMPjP9HR9785NneOomtl1SrA9jE8638R23oHRpQtjYbmjmh+aU21r2/tR1euV+R9+8KV0ujD8rryXdvci31leyj1TW3qP31cvFoWj43MATX1zcrfwDekv83Bt99x3qWVzWh4dMLbJ69g8G5uWQVIHyhEsDt326PSitpoe/9Y2cbfvs/7dt/gqPLhR81ASVsovsFx0dLepeINI+NTyt+QJpiLyZmF6PrNW3l5EgWD7t6hvABph0IFI7a5rVPZoP1hd2y/3XjP2ccnPYOJfQvh"
        . "JIJNzy6peMPu4Y/o8rVyFQOnEQxYcZdKbubypApmz2CQdkgTbOfguxd7sNgKXLHVdU3xFiltDJ49KBvbh3nsHf1UMfyP9Ku906IG2MWN8hrvOBkePOpRcXBawYBxMXlSBYPVjd3ceSJtkCQYeWXnfXA+MKNkjv2vv1QbA11SWqVy2LClyjj+RfqF4vo/CWesjAOfYF3d/bGNrXb09bRTByaeWblBgoE5T2Q7ZCUYlFfXx1uLzCNzhmxjWQsmVzn9dBVMVbWNKtYnmPyPoZE3ygcaW+7H9mDBoKPzqWqDJMGSYFbJHwPOLelrw3dkjIssBWPAZC5WRGvHI9Vub2GGUME4fqQPPH42ENtPJJhv5mctGIxNzCh/mFtcjct76e8iS8EmpudVLgbXVeZT8dqFAoQKRlUofYAKGXuiYK5D20XWgiEIwkh/sM/TNLISjLNSnqPLq1s5+/PhMfUdU90aQgXjW9IHggQbeDEe/6Bsl2QtWP/QK+Vr"
        . "83pyVsW4yEowrg4yTxpMODtHqGCcf9IHgrZEBGDZUwpLm02SYORlRbhwbW28fLj6Inn4uFfFSrIS7NP6tsoTAgWUyREqWM/zl8oHgooOc7hzeZY2mzTB5AD4YP/e2v2qcnzZ+6ba2K5d1ZhNFoLVNbSqHKGwQ5k8PsGaWh/E2yDispJdxxDbsTkGggSDmfmPym5IEgzkZdl1cWa1zS6sqNjPXw5iIV33s5XPO96XBchCMFfxwwAyHjbcC6Ufk4+ihDw+wUJ4OTaZ60+wYL7ZD2mCJWGeplyx9n3Ldz+T7402hQrGrHbN+DdTc8rXd+Wh7Md+WsGYlPYDQbBgwPKVPlCoYOD6vqmM0gbF9xxUqGCdT/pUPJjzxIYynh1D+rL6sJ9GMGJP9PgrBQPXTbwQwagU5T0GeEFwFSUuEVgFlTUNQb4nEWzx04aKZ+tz9QvYuqQ/41pWWZcqGH7c37gukIfHbpkfcoIVORsUBTtjFAU7Y/wDMTsz"
        . "fmY5mUYAAAAASUVORK5CYII="
    )
    WriteResource("playAd.png",
        "iVBORw0KGgoAAAANSUhEUgAAABIAAAATCAYAAACdkl3yAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAAEnMAABJzAYwiuQcAAAFcSURBVDhPnZQ9roJAFIUHFdFEG0obOxs6G1agdJbWUrAF1mDiDihcg/Q0draWhIbayoj/AufljjFG3gjISU5CJjNf7r1zGMYYgyRJGAwGaDab/JvWKpih0WggCAJYloV2u41arZbdVMYMsizjdrshjmOsVivoul6lsjeI9Hg8sN/vYds2ut3uL9V9gkhJkuB6vWK9XsMwDLRarewhkf+DXkrTFMfjEfP5HP1+n89SACgGvUTt+r6PyWQCRVG+tVsMeul+v2O5XPKoCC6jPIhEsMPhgNlshk6nUx1EolbDMMRoNKoGouGfTidsNhuMx2M+r59ABKCwRlHE86WqarUZUaZc18VwOPx2Y/kgqmS328E0TR7KHIgYRMk+n89wHAea"
        . "pvFXQXAw6zeIKqA2ttstptNpXvhEfoKogsvlgsVigV6vl91Uxgz1eh2e5/FcFPxPeX6+kNQGAQXXWsp/Kya75drAOGEAAAAASUVORK5CYII="
    )
    WriteResource("ready.png",
        "iVBORw0KGgoAAAANSUhEUgAAAE4AAAAVCAYAAADo49gpAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAAEnMAABJzAYwiuQcAAAbYSURBVFhHtZj7b1NlGMf3N5zTdr3t3m5dd61rS9uV0d1gjN0YQ01gRo1GJYCAAaNBcIRsLAMGieMW7jIDOsDAlIECAgpy/UUSY1QSRRJDMN6JqPCY533Pec9533PadQR/+Gb0vO97WD/7Ppf3ySj2S5C+ZP5zCZUfVSqnIdynk3IW3+HzS+ArlqEI5ZOhEFUkg7dQBg/KK0OBR4Z8VIEMefky5KLyZMjJpcrOkSErm8qdReVyUzldVA6nIocMdkWZdk22TEU2GayKLFYJLFb8qcgiQYb6yyeXbPJMlAhIlABMAOfzywo0SYAmUXAITQWH0FRweRo4hCaCE6E5VWhODZrdDFqmBo1ID80qg0zBIZiHkAFOMpkAE91WrIJT3Fak"
        . "c5tXeuRuGx+axIHj3EYcJ0OG8Ys+ao0DLanb+BBlbstP7bbk0CRF+hCVjGFqE8PUCM1msxjB3TndBnCty1R/XeyEb0ebYVtPCIJBGzvTs7DcsNdM1w40GsEVyxAO2uDuhU627/7VWTAl5tS5TSLQUA2TswzvVfXbpx3k9xteE4O2hnwCrqMxn9vz0hPFhrxW6XfC3Qsz2Z4Nr4ago6GAO9dQnUtClIaqieNSgdPr+qFpEKi0ThycwW0S9C6uNOwdWh7UoOnclgqcXg+udsHgsiBx23tr4+z5D8dbIDfHyoEbWTdZWx9rgZxsqyk4Fdq44K4fnAZ7+yJE766Lwc2xGdzLVi4oMwU33E/P7O2bxKl3SbkGTqmiqK+PNHPnUbdPtkGhz8JCVAVXH+fBjW1OwI6eCOxeHYWPttZyzkE9P9sH5X4H/Hqugz3rX1zFoDXV5BHI6tozM30kRNvrTcBZaKiOC277qjC3Fg5lknBQ1z/cXAMlJuAC"
        . "AerE1LmNgpvbWQAPlHM3Rpvhy8NN7D3z5vigwGPhcpsIrrvDqxQFC1G0ygV3Trez9SvvTCW5bfkLFez/+fP8TKgocRJwl4cb2d6T2+pYfhPB1ccwVNWqOkFwqG+OTmfrp7YnUoAzh8a3HzKMDtWwc72LKmD5vDL2+dzuOkNBSAZOXxDWLwuydXSTv8gOLpcFvhjR/igHBuLw4pN+9vnexU6YVOlmBaE5wefGmnA2yXFphaoeHBaDFfNLSeJW14feCJI1EZyZ7l3qpA0zcRp1WzRsh78v0aKAhScYyISyUiv8/hl1NX7pRMzNVdG6aiM4fSXFnPZ0ZxG3pz6WQwpCa10+3L9Cn+G7f/pEc+a6pUGub5saz+PeEQm4GTTax6UAl0o/ftwK8ah9YuAQms5tA0sDbP3QYBw8hVhFJdjbG2HPt6wIM3DYeojg5rZTcBSaBC63BWY18WHW1eRhlXT/gFYoVH1/rAWy3FYGDX/WRXO5PY+VudJ3"
        . "XDKd2VULjQkXOyOCO7yxGkYGY5z2r40yt2HPhvC+O6YVm4ODcVizpBL6FgdguD/KnqMrCgutkKs0urUxIzixZ3uqg3dccyKPFYMSH18oUN1tRQQW5jcMU4Q3OZTD7SnzORk4SR7HcWpV/WBTDfxzWQvRff0RZT/NXz0LtbyECgQspvlNDVFsdJ993MudSaWXu/200U0T3MArVdye8mKH1n5kyrCvt5qt3TrRquQ1/j6K+U7/jiKPnblNAccncT7HhdjzzSu1hIsQa2sc6YETml16Q5Dg+NYp3JlU+vztBuI4vB2I4Oa0UXAqtFCFC26f0r7DV+9P528GmTLsWR1j6zfHWow3BIsEPo8DjmycAkcVZbltWo6TSaimB66mWkvkKLw9JANH+zi+h9vTF4HViyqI26ojdvhX5+AtK0KGa1X/Ei3/oTC3IbiEAO7YpgRsfzMCO1dFyL//OM/3cQvmlKQJTnEc3g4sElSVuWFRdykTDdWHcBzq"
        . "yFtaYv35bDtUVVFnieCS6er+RnIX3fCaFkpYpRNxl+EuGqiwkxZB3bdjVYS0HSK4VBp6PWyAZgpOcBvmsue6irl3zW7yEmCqJgRudiufMFfOLyVh2LMgfXA+nwy3TrSwZ2d21oFHuB2orcfIeu0P9cvZDvB6rJCIJgeHt4YbozNIj4atB8trwpxNBKcPU7UAJAeHjsNQNczWHq0wt2FOo+MiSRgXSdwFXt/o6sdF2WmOi/jJhwk0YUBpzG0aOH3PJssoGqIqvP8VHLYf3KiIjYuSzdgk6jY9tLSGk/y4SD9nwypqBk2soho4E2hKXuMcR+6MDyvSXojSKieFZuGhec3H4KZOE4eTCjRXqolusgGl4DTS6ArgeGiaVFh6ZRi/uJloty8+J4CIsDejoOhPiblMDc1U01x9XksKTXSb4jIDNAeu29ICZ+42WhwYOBNoqP8Apw0Xah91IA8AAAAASUVORK5CYII="
    )
    WriteResource("rushOn.png",
        "iVBORw0KGgoAAAANSUhEUgAAACcAAAAWCAYAAABDhYU9AAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAAEnMAABJzAYwiuQcAAAJySURBVEhL7ZbLS1RRHMfdN1FB0CLzllEi2MrFCK1KaNPCauE4kwpiBLoyey1SIsIeix5jhViWCx/gK1O0HLGagaYm0ZpxonSimqJBZ3yM/8GvvtfuMN7fuXOPEaLQ4rM553vufOY8fuekFe7YQGuVNH3DWsG2buXOHLJS67UaGnv5jL589FN0+jvNRn/St6kJ8r8aoS7nFao9ls/GAZ/rCS0uziaIL0Sp5uhBlhsdGViWA97BHirMsIjlyval01BLIxtkBD5WYc1KKQfCoaD6bRk5G+QydHKOzM007h5iA8z4/GGcynK2p5QDnt52dVb+Sq7j5mUWluVFd0vih43kQMO5ypXLYdZmImEWBlOBURpsvkf9D5wU9HlYP4jHY1SZ"
        . "t7S8qeTmYhGqzs81lStKlrtQcIAFAWbEvmtT4t9iYG/DDZYD9VXlpnJg8r2PivdsNZZTdHJ3Tp1gQQBpLaNRYd3LcqDzdp2UHBh4dFde7uHF0ywITuZmMjmwMD/Nslh6WTkg2kb/RG5+bmVyqJP6NhHepz1UpFjILrWsR0TLmsVyAIXZSA5tw+1NrF2PUA4S+iBwP25jB6Kv8RbLgVQHAm2l2dsoFBxjfckI5Ry7twj3AJj0v6X+Jqd6SifeuFk/MCslaEPf+cP7hftVA3J2yCmrWIQ1OdB86Szr13htJIdC/M7jYgPMkLm+kuVsykbyufpYBhjKAfXib73PBhkhe/EnywFUgUg4xHKanEOxcDkNPJnarteqD4GvnwIUm/mhPpnwugh4n1NX/VXpJ5NIDtSVFLCcKrfTRG41wdsNFz0KL04plvS/nAzL5P6IHf8t9wvU7pl6nprZMQAAAABJRU5ErkJggg=="
    )
    WriteResource("train.png",
        "iVBORw0KGgoAAAANSUhEUgAAASIAAAAVCAYAAADituMXAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAAEnMAABJzAYwiuQcAABPHSURBVHhevVz5f1XFFe9/UMl7L/sCIQlJCAkQghBCgAABEpYErFKXClbrimu11Na1iFU/7ksrLtVate7WtbTivm+t3ffV9lO717Z2d/r5ztwz98zMmXsfhPaH7+fde+fMzJkzZ7535szc956KQlEVPOBZRaGgJgEVMioqCqpQLBnofCVVdO4J6T3y8Tz2nurEPdehwtXLyLv3XH+eB9eTJiV6Js/1syQP5aNre0/t8+rl8va+mN67Zbn3XD+qwylbKJ+30y+L66Dz2ja65YT2JL0T+0+qEPWie9suW5enB7MlL1/Mz/Vl8r7t/P4h+zjlBHqF9qN72JHq4HU5sl76PpMqnPqDdujyzS/X128Xh5b35SIgv9L623Zg3Ji0OJKx"
        . "5YDn5c/KA3SHPXYXfj74WvAssQ2u38Mb7sIYzzeoNaweLH6j4eA+EaWwefS16XCQF9WJcimdO0Zwn+QxHZx2mr4mIrJ6sjTreKydfhkRIkrbwBw9QkT82r/ntqb6uAzVwWUCHVg+Ghj8eaqrq5dfF+zPy/Tr4O0iHSTdCdxuXJcsXXmZtgzWftz79rX3vD4mY8pI+4jL8/b4spRudDLPcE12Iv05qfj6UzmkNyHN4+b3gXoCH0meZUMYiwHp+M8lGYakbp9kygHZzUFFSj5+uiYiHzU1leqo/TvV7Z8cUN+8Z5X6zRPr1D9eXq+B61duHVaXf2SuGlvWqhuy/fg5Sr2+n4N/v7rBIRXuAHgORSDj50NZJE8OBPT3NqmLT+lTj183pN7cuUa9/eyYzv/X58fVjx4cVQ9cvkid9IFu1d5So+WfumFpUDaeGWcyupy6uUe968kAj+8YUpWVjBAxs0qun71pWSBfDrYf35s6VKGoZrTXqdMP"
        . "n6m+/Okh9aOHRtUfnx5T/3x5g/r1rrXqW/euUreeP6AOG+9QNVWVOp+2BTmHN+AvOCm0fzmAPUYXTQ2e+/jPaxvUW4+tVS98drn68KZuVVNd6ehBgEPh97TNPUEZwKNXLU5JIcnPiSDWZ5AfEfR84rqljk3wu2aoJZADVi5sZnW7pHXelt5APg9D8ybbFzW1/wuXLQrkgNOPmOmRESHpx2JRHbSmXd1x4UL17XtXOb4NX3/upmXqpk/0qy0HdaliaYL9vTi0Yx4+eWKv7ltpvPr4w1Nj6ht3r1QXnjRHtU2ttkQzu6tOvftaKH/ounZDRNYpEhzz/i71+6fWBRliQP4oESWkQ2VTXfRMahjKInl0Xmdbndp5zZJALoYLTjT5Y05NjrPfijb1r1fC+uEITfVVjr6UZ6JEhPylUkltO65X/e2F9YGMhO9/YUStWdLikLJvzwk5pjDA8/D67StU+9Raxy74hUPh+mt3rgzyAOjvjtZaq78/"
        . "I4r1WaGiIBIRcM4xs1O/yiEiOyPyZk97RETzQUSpb7ROqdYval8O+O79I6ydnJAKqmVKjSZ4P08MVVWlifX3/5iION7atVYt659cPhFRp1z6kbmBYB6QN0ZEelnkzYrMm72k06SGERFBdlZnvX4T+zJZABEhb8ypUX//7Cb91vHTMRvp7qhzHNUH3k5+vnJARHT16fsGaXn4x0vr1fIFU6wNaRDT/YQcMzLA8/Do1YvtUgVvdBqUQ/OmBLIc27b0pjMpTkQVcp89mRBRTE+8TFYMpCSTSURkP29WNhEioracceTMQIZj1aCpPyUigwevkGdRMUyciGT7ZGFPiQh4c+dq1VBXGSeisXbtA3ZpdsjadlEwD2ZpFnakRERUFz2TGkZLM8SO3oi8WbOQNyNqmVKtfvLI6iANM5TlC8z0nQ9y7mwApt+//NIaiz88HRIa8KvH1jpyWw+fqQ5Y1RbIlQuUUVdrlkQ0mGhgffzIWU5dMfLGTJfL"
        . "3XPxYHSAl4OB3kZnUMNZbzy3P5Dj+Omjq1VBB3pT8iIbx/osi4iAHz88qiY3VmtCLIeInNllBhFxW/kYmNNkiRjlYtbj5+dAmMMloaJqba7Ry15fNgsgojP2sL/vvWQwOiP6y3Pj6k/PjIk499jZe0xEwKmbu6NEtGmsXdvQEhGWJL4QgMxYjnx22wJ15da56vMXDGjneCdZWmQSESMdS0LJM1xLDSMi2jzeIcZvABj+vksH9ezixnP61cNXLlbff8A4QhYRPX/zcnEajDZuGuuwA4P05QOe68/vj3t/l6gnliDk9JRv145QJ+B3T67TpLDjzPk6BuanE47d2GUHEC/X6pToPrOzPsgLHL6hw21TxgA/YkOn6p1RrwZ6m9T1Z88P0gEsi7hNaqpL4kzTx/rhVqsDEX8mERWKUT0JsB9eXjEiWrGw2dpKLyFZMFYiIgotQD+yNdeVE2hs2ciBF11TA5b8KREt7Zdnj9edNV9Nn1an6mqr"
        . "9O/wQLM67bAe9eVrk9ilF1SeNV3u7yP2m87kTL4YEeG5U64ep+n4jRERxiBIpq+7Xp1wcJdINo9du0TNmi4T0QfWtmt7aCKaO7NRFMLMob+30XYGR21tlTpgZFo+ETHiIZBDSA0jIrr74sEgDbjo5D4dLCVHprKA3hkNarDPTJklp47hbBZnsETEd9Y83Xndx+YRUXKEoLq6Uv39xTCG8JOHR/UsjbcDJOzLAXddtFAVOfGwPFz3GBF9kIjIIk5EqxdPteXVVJXEvgJBcaI+duP0QOaxa0Nivf+yRQIRyX1GRFTOYD/+wC61tgwieu8+7m5hjIh0u0i/GBEVinq24+eX2n3qpm6HiObPbgpkAMTgsEIBcbmkICNORJ2BbJyIWqxMBZM3R3LiRLRti5ktEV4UXvTfuW+VmtFeK3LM/qtatS01ER21/3RxMMFxYTSfhLSDsq3AWIzIDq5Ejhw7b0aEtB8+OBqkYfpLna+dyD/Xwn4lp5aA"
        . "HTI+uC0RkROygUvtse3QRCTbrqOtzpaHcvp6ZLI//4RepzzTroJewviyX/n8ClVMHNPXiQYHrmd21gV5gZCI4gN8dFG6y1RdKRMR3tx8kL54i+uEWHYg5oZdFP4cu4NtzTWpfTL6rNwZEYBdppMP7Q6eA8GMiNkNg8mXB9BmCbAZ9WtTQ7V654VxJ98PHhhRHW21up38+dfuWunYHhsXmA379RIQ/3rmM8v07m4jkVKA0l4hohg+fcY8nW9SRXlE9PzNYQwVq632qdWi/48tbTHBahgEMQZpMOnAbR4RZQSryen12SJLROYaz6WG0Yzo7WfczgVu3b7AdGJyNoicgYxMTo1ryaklwIkwkzLOkQ5mclLrOOy5rSeLiGh3KJFF/EnqiA+9b3raDlb+k9eH+iMWoolIB/tTHbhz4z42I6KlGW9bjIgwK+vpqNWB/RvOkeM+p23utnrv29MQpO/81BId38FA8tPOPGqWrj8lInlppoPVZRIR"
        . "8OdnQ78BiIg4YZPtYkQUw8giExwHThGI76ykbdJ2Pm37U38dd2BXICPht0+sUwevbQ+IBfh/EBF0lcbrlR+dq7o7avXy7MRDusSY1/2XDarmxirR/xHEzyUiTKdiRMRPUecS0W7MiM5LdpckIvrc9gVpmTSYbJnsvlgSnTqGZ25cZo0dG+D8mUtEOUuzcokoKY/yxIiIHIoPKHJsyh8jIpoRWdtlEFEeENycOrna2kbaDTxotQlEYtaA2QpPw6zB2idph9RnsEOhIk5EfrkxaCIiu7ET5YC0NMsCJ6I37ljhpGELf9pUM9sbWxYuE3EeSAfrWf04Q4SzZL6sD4wX+JFPLnEiQozIjSntERElekrjtRyML2tRdbUl0f+Xzjfb+2ZpdoD8Vt80brbWJLgzorAjiYi4rCWijIYREUkdg4N+lN86Md0nswSqQ3LqLOAwpHYMNjD8e3q2O0RE+fu6G8SOOP+EOTqORG2gdv1MWJp99Y50acYH"
        . "MOlJOvaUszSbIBEds7HL1omlGw66+jJ5WL3YnI8iW0p9hhkRls4xIvrwod3qb0LszQe2+Kk/nKXZHhARlq0oZ7BPjvFkATO2xgZzSJUDL/bx5a36ZYvZj5+PcO/Fg7tJRK7snhAR6SiN1zzcct4Cbe+qyqLo/wNzGlMi2jcSrMYbeP5sOViN4CtOVldVxoPV1NEYYDSDontAahgR0T2XyMHqC0+eY0/2msGYEhFOKyNYHXNqAOdfrtgavr2x24P8RBzWSQQi4unlEJG2V1VJHDDYEGibYk6Da2cpFDVh+HIAgtVcB0cnsnVWjGg9jxGZdsUGeAzY/dlyYJcug0g/FlzPw50XLbS2jPVZHhGNDJodJakPOOhAI+nNSVwiIvim7wMEQ56F6G5iHrC7hHIxJrAdz/sPQOxo48g0MX6E3WGfXOJEhKUZxXKJiMJZGrBhuE01NlQnqLKoTk72A9J4zcKOM+epUskQP2JMEsf09dSnRARkbd8j"
        . "AHXztn51xda5mrF37RhSbydr8cb6qigRTWmqVs1NNaoZv5Nr9L1+NtkMPKlhdPAva/sebwycicByAI3FLgwFRPEM7ZGcGp+C1NVUqvraKnHG8aVPLbFO6jgHOS2C42zg4LqsGFGSH3bz5QA4HI73X/OxeeJuC4Fv3ztEZPUzv1Ei8pZmaGtsgMeAJRntTNJMLuvIQRawi9jclJ5il/qMiCg2cwMRoS2PXLU4SOPgRGRJJenfGBERURHxUF7c19aW9Gc5fr5y8Optw5oUMBZQxh0XLVSbxjs0oWB7HvXgpfg94WySPoelSSUll1nTw/gckC7N8onI7Jq5sgDZKDZes3D8QV1OIHvFwim6HziqqszmgSUirFMlxsoDiAizGP95HrDEkBpGRAQjYJfIT89DFhHBqeFQKP/A0Wlie498X2c6sBPy0W9+ikElnUKDOXdGxAhi/714oJFmI1QHfxaLEelgNVv+aSKKTNWxfY/ZMIjHTzNxG8Ra"
        . "Cqqns14MUOLFBuLdde2Q/n32M+FuCrD1sB6rd6zPkBYnoqnavjgcCBv56QT/ZLUhl/KIyLzRU7LH9dHCUQUAL23d7h1D+qXi7xgSFvY1aSLyn1Pd/jOC3gBwiAi7ZuUQkUGsv/MONKLtkl4I9Dc1VIpjFd+dITYE+82b1aDPQcEmBNho40ibISLOejij4xeWh9iMKA/Fkrw0Q1mYsqKz4eS/2Bl3LglXgYgih+MwgLgz4iCkL4PZid5a9hzPfzsQwcSIqN0horROKaibB3ziMZx84kE68Dc6npdDRHpGxIgIZcRmRHSO6NLT5M9+cBgP+WM+g+W+HfCJXtKRDHxUjeAt0qU+09v3GYcGoT+Vv25pi0iKgCEiI2dJKNFNepH6MyJqB0HapgYR0owGdWGAdU2rFXXC4dUYEcWAFycObPIZi5kRyf29N2JEAD4pySIitHPDcIv4Yj/zqJk6HfaX0vGBNGwbfH2PXZzdCTxiHbk3iQhOQUSE"
        . "AdzeWrdb3+OAiGJOTW9XIoXu9jrxjY9T23yg27chJ6EEeSerqS5y/MpSSbex3I9esbsE5yMd/PpJJxpg+MU3en45gI4RwSH1ssp8KZ9HRPgoU7IRlkKlQlH9/Ivhi+Llzw2n+jE74s3qywI4OYx0qc/wLDNGlJzpITtfeqpMnPwcEf2bAukXI6KgDQkJ4UyYLw+gbp6HZlLSkhyfBk1rqQ2ex4DdQWwQ+MSST0QT2zUDNBFFVjD8HNHLtwwH6fgKAsuvGBHh8w9nacaBo/p4eyIe9PW7VuqYDLYlccAKa1pMN286t1//TUWpaAaWX0EesogIxqO3EK5BSOh8fL6BTv35F1fr3Qe8aRBnwF8l4PnZR8/SZ4KyiAjt4+SAU9W+HIAzG3wQkRPzvLjOmxFxeVt3oahJEH8PgSnqjx8a1VNgHID7zePmb0BuO39AfXB9pz1FnkdE+C2LiBhpodyYY/KT1ZcJsyI4Fc7QSG0/8eAZVh/edpCz"
        . "1OfwM6TH+iwrRgSC0vUkdWDz5NVbwwGxYiCdUcLxrR0j35oREZEf8uvLt4b2AOZ01yd6GHkiIsR/fFkAu9U4Xb39hF7tB9gpBulrv35pvR7EOFqCD4Xti80hIbPcyiaiVM4QkRwjykK5RLRhuDVIB07ZNGNPiAhGTJAY3nQEOVU6CPOg5RIjYJajHYCtV4PBxe+1E7tlBQPaDlC23GD183typHSZlLbZlu/pwZ9xPfxyebrV3csj1pUs+Xg+m5/rwOzi1+HU49tPqI+eEUlYeSGPHeDsl6c5/ceXL56MuTe/FOC2zyJ18nuqQyqPt5XufT/g6QD8UF97uto6kZ7c4zkRV1q3axPnOdON9PWRjjGeJx/+TIiPpXTmw2dAfroELuuXz5DoQPbY24gQEbsPDJgYJRcu0WjigRMyI+h0XFuHSWX9OsgIJMf1IxlyCCpT33ukYsuw+al818msjDcw/GdUD6XzX9KDl+f8Ju33ddTlUxrLTyA5"
        . "fs/TAWsLL39qQ0YkkcOcjq1IPnFK8gmrAyMinp/KJPA/mbNpfh4u77XDyjI5m4fF4riP+GXC8QO9vPK4nbS8Zw/eNqmdvBwfwRjzYG3O+zSxu70OiEYgjwC7I+uC6+WTyN6AE6xO4c6GXAO6g8ISCfslpanjpE880vs0rzW89wkDlZU6IesstqXOZYI8kY4mHXxHSsuXnZ/L2TJYPtJBSuf1O3aQ6nTsGJbNywrabtM9G/D24JqfSvfk7DV9/gLHTNJ4uwLbJOX5z2N9QnlIb5uP5/cIIsjD68goA47v6+DYmNWDX5ohObMw/u+MQjupTB+67BwiImh9EntbOAQhkYr/jO5jJMTJTEo34Hr5JLI38F/DMudL1yGHfQAAAABJRU5ErkJggg=="
    )
    WriteResource("trainAgain.png",
        "iVBORw0KGgoAAAANSUhEUgAAAFsAAAAVCAYAAAApZJKFAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAAEnMAABJzAYwiuQcAAAa1SURBVFhHtZn7bxVFFMfvvwB39/belnqhQkspFOwDQkt4FYQCbWkLJBhCIBpfKAkYg/ALaiwqvnhqIhGFSIiGp8pLeduAimiM75ioUWIQJRqMilE55ju7M3tmZl+g/vDNzu6cOXPms3NnzuzNZB2HslmH+ma9qywHygbqm6U+hmDjOC5lIbR3XP0+RGjn1buiPe5FG9kn6lksnn1Ye9h69lr8fnvpS9jzMcGe9wEfjAHu5dh4n1H1KkbeB6uT5QwGwQ1sBaC9QXmd4Co6lKBMZRlsA7zXuWcnX5qCBxn3ciBq4H0C+ByUOUDPlw6f96HuQ+q9sbE+Q2DLOh4j98H7QjnDgysUcnT7nBra/sgY+nhnK/1wrIP+eKdLCOUz226k"
        . "tctGUkfLQOG85+56ovdmafrr3W4G3A+WldHPn2e6rXarFjdoMx1tUB5dV6TH72mko5sm0rlDbXSpt1P08eupTvryten0ytpxtGR+LQ0eVCrsTzzXYvnGMzlGxHDvwuGWDYQ+SnJBDNIe6n1hkmWfRj2L65UvARuzZNHcoXTxRIdlHKVE2HJmK9DBs0jYPmD4HlpVRgefnmDZRenRJQ2iXRLs2VMqRYymzae7WqlYnvcmBFsipa4V9iofds51KQNHa5aNtIySlARbzQqUxc8xBWx/oCOGlNH5N9otmzilgd1UV6RLvTOt+gtH2mn4kH4qZvjhy8S/mdmAjTFtWDGKMvM7BlsGaRQL21/XJGD+c0Q5Djb0wctTrfokATZ8R8GurCjQ1/tnWHW/n+6ilqYBagZL2GbMe9eMo+9eb1P66aT90qDzh9s1u+W3jKDZUyvpytlZlPlsd6vVAEIl3ubWnmZav3wUvbR6DJ3c3EK/ne4U9Ymw5dLB"
        . "Njo546Nhu7Sws5quhMQDfX+4nXY/NZY2rhhFmx9oon3rx9MXe6eJOsBGP2GwT22ZRKe3TraeY4wLZlZbcOWsFi/A2IClHZZd0x9UPaiUjd/TkWcnirqMaQxhBjTVF41OvEwkn3dpTmtlLGzVkb9RqiD9+2jYDu18YqxVBz22tJEK+ZzyzQdeP7Scxjb2j4QdpfvvrPOBxsHW125ps2hujeUPUrB9HyUlLl1+u0vUhcK+uXuIAdqDLdcyqTSwOZx42PXCDhmGWff5nmmBn5DBq5npuKlhI/PIyhyd5eoQn+nqOUsh42AjK+KwG2rLVV0o7Npqb7PgoKXSwOagJQSxhifAhu0vvd4yxbXt4TGqfRhsCexqYGM5rB9WHoDmfv17OUnUMzZx4mBLe9hObq5QdaGwhw0uM2B7wK9qZvOMxJ8t8vATBRt2YbBfXNXsw9Rj4r5ln2lhQ29unkSOIw8w+kvUYBvZSSrYvm0i7AWd1Ymg42DzoLRy"
        . "EmzHpa/22cvIJ7tajXgCvzrsq1uzoaXzaxXsAG7gk9+ngW2u2Y1JywgGHGyQWerDYOdyjjhBuq4TDdvIQHiQmN2RsLMO7XoyfINcvbRBbZB87YRqqkoTN8gDG8fTuvvs8wTybhyg+Eu0YLM+ZTkqGzHXbG2DjEv9Tm2ZTFseahZB4qeMFEYeCvqV5SJhV/QvUEUxTwOKeVWuKBZowHX5yJmNYy2Ci0v9fjzWIV4GUr9NK0fTnjXj6KMdXk6OQ0PUMoJNt19pCZUVcvTNATvXPvTMBG0W42rCFjMby5i/P9yVEjZ0VKZ+89qv7VATBTtJjhsN2/slOPT+9ilWfZLiYOOZnJU3Ta+y6qHb5tSoWauuDLiC7d/HweYvCf0iVRaHGtwghzUbJen/gg3h6HzuYJtlE6c42McZbADcv2G8ZXPxeAdVXV8aD5stXXHLCActJY7rMohbZ9fQhWPpP0RdK2w3Cbb/M64aWEqvrrOhRCk17Kwjsi18"
        . "NTTtcDrVYAt7O9WMg21ukFLY47Tv2diAcKBBXvvhjqlijcTnVcD5+eRMsT4+/2CTyFbg4L+ELfNsCVwGid0cR3HsF98enCFSw7/PdtPlt7rEJ1c8X3nHDSJnToItIWCW4vRo2kHz2qoM2DpoWU6TjfCXg7KCzR2Fy079vHVM/2NA+9OAt5cA/T8M5HcTZCdiFrAMhtvygL1BBLNGA8KyBTNNE382sFjk5mf2p/nh2UfEPY+N1/OrGlffrAdbSjnSBKfhf4lpsM2rBdu3VbCDvFv95HjK6N9b4DgoA7Z3TYat+jN88jpz+bBgM8lYeOy8Dwh9aLDDgXuwTcgBbP0NBrD17yKi7MMNggr5UCUC1UHJOvnClU9jfVXQjCVAgxk281FvwIxqo55FwDXtpXD/D9ZgOht8QiFMAAAAAElFTkSuQmCC"
    )
    WriteResource("watch.png",
        "iVBORw0KGgoAAAANSUhEUgAAAIYAAAAbCAYAAAC5gfcMAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAAEnMAABJzAYwiuQcAAAZuSURBVGhD7Zr5b1RVFMf5cyguccGYGDW4xTUtCCEFJSggUEEQYtjcCNiAgIIiouwQtGWTtnSbbrSle0vb6d6ZrrTT2Tqd/gfXfG+90/fOuW/mlWX4wffDJzTvfO95b958773n3GFeTup84eBAmUcvODgAxxgOWhxjOGhxjOGgxTGGgxZmjIZDX4rp6bCJyYkRkZOWIuO3v1rO4vU/bo2Nz09/XkSjQaap2rPKdJ/cJU+I0HAv04HyLakmbeXOFUxjh+hUkH3g0ox3hPvST2KopkAEh7rFpH9E6iLBMeHvbxPe0uui6egOUbjqJakfri1meXGN5m06tovpwK3lzzJtPPB809EQyxMeGxB5Hz7F9Iq2swfYGCNToXERGOgUo41l"
        . "ou1MpnCtf5PlMMKMUbz2Ne2DlWx8W8Z1xvC4smPjq79ZzeJ48fQF1exdJ6an+X1Az43TJu3DMEbR6pfFYGUu01jRfv6QHJdsY3RdOcFyKOoyP2d6RSJjUKKRgHBf+lnkLnmS5QLMGAAziSZqOLRNxqp2f8RikxPDcgVA3H3xCIuPtdewe8T7kjCLby17JqZ9UGPA7KGRPhaPx+MwBlYErAw0x+x9i9gYxVyNoaCTUKE1hqc4iyXovnFKxtwXD7MYqNyRLuMj9S4Wwyww5sfsxZdGdUYaDs8YEVRsXyaCwz0mdOOxHRg1WDpz0xaIcXct0ybicRijLnMTG28iGhKuda+zceB+jQGwetN8WmM0/7KbDVazHv/SGOj8+1e5auDLobHa/Rvm/CFGm2+z5zKCL52O6bl5hulqf8iw3LJCo/3C47oiOrN/kzNnoPwfMdF7V8YehzF096Jg+afjgO6dYvJg68ekrT/whRiuKWQaMFJfwvJpjVG6"
        . "6T02OBrxi+I1i7T1B/B1N4vyrYvZdaAKOUlaigh4O0zxSOCeGG0qZ+NKM95lz6awawxPcTbTAax8VsWca90bomzT+/Jv3Zf1KIyhq+3utVTKbdp4DVui2raNWBnDpEtLEfdaq7kuEjBt3UBrDCSY9A2xBD03z7JrRrqunmTX/H1tptxVuz9mmt6cc6J23wZ2nW5BRuwaw+9pZ7qJnhams0JnjLlg1xjolOhYzPLua3+w67ql35YxUueLuyf3Mh1QE0GhN4ZFcYhVg14zMjU5wa715l0w5UUHQzVYaWT7SgrEsG9Q5C19mj0bsGuMSGCU6fryLjKdFckwRu7iBbImMo4Lj8+0p1g1ac7ByjyRkzpzfKCwawx0NlQHUOAbdZbGaP1zHxtM0RmB0nBkeyxnwcoX2Zhxd10srps1dQc2s2cDD2IMatZ4JMMYd75fy8Z1Zc+ulqPNFaYYzomKPn3VlMOuMVDvUR2wbQx0AnQwxapDMeL6bPYg"
        . "peX371g8Eehy6LMBu8bwe9xM5+tqZDorkmGMgYqbbFwi2s8dNOWwa4zm418zHbC9leDgA6dlNIECp6FY5lHZ05gCMWNOX3cT0yQELZrBXAq7xtBtXaD9gnXxWfTJK6Js8wfyb50xUCyPd9SbCA6ZtwJFImOgMEfxR8clIjDYJVtxlceuMXSdiSw+yXNaGgOgjaFJFP0Fl6UGyzKNKbyl12K57KxAVnRcPsaeza4x4rWr4TGvNA7aVRR53pKrYryzQcY6s47L8TpjPMyupPV0JhtjF5wyqzxWxshPXyi3cKwIOIuiGoCtij5XXGPE2ypUZTxztM3joOXEt7FcKPhoHPXG0J0CE7qZh5WHHt3aNQY6rLG2O0ybiKQYIy1F2zWhCKfvJRLi50PesuuxXDpj2KV2/0b2bHGNgR++aBKAgk51C+h/p8I+pgHlW9NmNMuf0x584YyB3rP+4BamA2hnjTrbxsAZwZpF2mP+eCTDGFW7VjI9aDq6"
        . "k2l7c84zHbYAdUZ0v8aQ38F/P5AaiWsMfCjd/ucpyjLp0D5RDcyjDmLwayWNg+o9s0uhAoajhzpgqDrfpJuLMQBeIGYYHWNFMoyB90j1qOvyVyxk2ortS5kWtJ7aL+NzNQY6G3xGqzorrjGAbhmmsxcOpxoUOarXHtOctmEG5y7mJ3hAtxfig2DmK81cjaEoWf+WPO7G8owCDgZGbqx6eCZcR6uuCt5HZYz8FS9oV9r+wr+YVoHTZarHfxXAjE9kDGzb2JJHGsvkD504aaX5jSQ0hsP/E8cYDlocYzhocYzhoMUxhoOWfwGULlRAQ0OwMgAAAABJRU5ErkJggg=="
    )
    WriteResource("BirthScan.exe",
        "TVqQAAMAAAAEAAAA//8AALgAAAAAAAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgAAAAA4fug4AtAnNIbgBTM0hVGhpcyBwcm9ncmFtIGNhbm5vdCBiZSBydW4gaW4gRE9TIG1vZGUuDQ0KJAAAAAAAAABQRQAATAEDAA+DGWsAAAAAAAAAAOAAAgELAQsAABQAAAAIAAAAAAAAvjIAAAAgAAAAQAAAAABAAAAgAAAAAgAABAAAAAAAAAAEAAAAAAAAAACAAAAAAgAAAAAAAAIAQIUAABAAABAAAAAAEAAAEAAAAAAAABAAAAAAAAAAAAAAAHAyAABLAAAAAEAAAOAEAAAAAAAAAAAAAAAAAAAAAAAAAGAAAAwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIAAACAAAAAAAAAAAAAAACCAAAEgAAAAAAAAAAAAA"
        . "AC50ZXh0AAAAxBIAAAAgAAAAFAAAAAIAAAAAAAAAAAAAAAAAACAAAGAucnNyYwAAAOAEAAAAQAAAAAYAAAAWAAAAAAAAAAAAAAAAAABAAABALnJlbG9jAAAMAAAAAGAAAAACAAAAHAAAAAAAAAAAAAAAAAAAQAAAQgAAAAAAAAAAAAAAAAAAAACgMgAAAAAAAEgAAAACAAUAiCsAAOgGAAABAAAACAAABgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABMwAwBYAAAAAQAAEQAPACgEAAAKH18xRQ8AKAUAAAofRjE6DwAoBAAACmwPACgFAAAKbCPsUbgehevxP1o2Hg8AKAUAAApsDwAoBgAACmwjmpmZmZmZ9T9a/gIrARYACisABioTMAIAKwAAAAEAABEADwAoBAAACh86LxgPACgFAAAKHzovDQ8AKAYAAAofOv4EKwEWAAorAAYqABsw"
        . "BABSBAAAAgAAEQADcgEAAHAoBwAACgoCbwgAAAoLAm8JAAAKDAdsBi0LI+xRuB6F69E/KwkjcT0K16NwzT8AWmkNB2wGLQsjXI/C9Shc5z8rCSM9CtejcD3iPwBaaRMECGwGLQsj4XoUrkfh4j8rCSOPwvUoXI/qPwBaaRMFCGwGLQsjPQrXo3A96j8rCSPXo3A9CtfvPwBaaRMGKAoAAApvCwAACgNyEwAAcCgMAAAKKA0AAApzDgAAChMHABEFEwg4YQMAAAAJEwk4QgMAAAArBhEJF1gTCREJEQQvFAIRCREIbw8AAAooAgAABhb+ASsBFgATHxEfLdgRCRMKKwYRCRdYEwkRCREELxECEQkRCG8PAAAKKAIAAAYrARYAEx8RHy3bEQkRClkTCxELbAdsBi0LI5qZmZmZmbk/KwkjCtejcD0Kpz8AWjIlEQtsB2wGLQsj9ihcj8L12D8rCSNSuB6F61HIPwBa/gIW/gErARYAEx8R"
        . "Hy0FOJMCAAARChELBi0DGisBHgBbWBMMEQgTDREIEw4rBhENF1kTDRENEQUxEwIRDBENF1lvDwAACigCAAAGKwEWABMfER8t2SsGEQ4XWBMOEQ4XWBEGLxMCEQwRDhdYbw8AAAooAgAABisBFgATHxEfLdcRDhENWRdYbAYtCyMAAAAAAABaQCsJIwAAAAAAwFJAAFsTDxEPI+xRuB6F69E/MjwRDyMAAAAAAAAEQDAvEQtsEQ9bBi0HIFQCAAArBSAKAQAAAGxZKBAAAAoGLQQfQSsCHyMAbP4CFv4BKwEWABMfER8tBTiuAQAAEQoRCVgYWxMQEQ0RDlgYWxMRERBsBi0DFisCHxgAbBEPWlgTEhERbAYtAxcrARcAbBEPWlgTExYTFBYTFRYTFhYTFxgTGDgOAQAAGBMZOOoAAAAAEQcRGREYbw8AAAooAwAABhMaERoRBxEZF1kRGG8PAAAKKAMAAAYzGBEaEQcRGRdYERhvDwAA"
        . "CigDAAAG/gErARYAEx8RHy0FOJYAAAAREhEZbBEHbwgAAApsIwAAAAAAAABAW1kRD1pYKBEAAAppExsRExEYbBEHbwkAAApsIwAAAAAAAABAW1kRD1pYKBEAAAppExwCERsRHG8PAAAKKAMAAAYTHREaFv4BEx8RHy0bABEVF1gTFREdFv4BEx8RHy0GERQXWBMUACsWABEXF1gTFxEdEx8RHy0GERYXWBMWAAARGRhYExkRGREHbwgAAAoYWf4EEx8RHzoA////ERgYWBMYERgRB28JAAAKGFn+BBMfER863P7//xEUbCOuR+F6FK7nPxEVbFo2FxEWbCOuR+F6FK7nPxEXbFr+Ahb+ASsBFwATHxEfLQ0REBERcxIAAAoTHt5HABEJEQT+BBMfER86r/z//wARCBpYEwgRCBEG/gQTHxEfOpD8//8A3hQRBxT+ARMfER8tCBEHbxMAAAoA3AB+FAAAChMeKwAAER4qAABBHAAAAgAA"
        . "ALMAAAB9AwAAMAQAABQAAAAAAAAAEzADAFgAAAABAAARAA8AKAQAAAofaTFFDwAoBQAACh8uMToPACgEAAAKbA8AKAUAAApsIwAAAAAAAPg/WjYeDwAoBQAACmwPACgGAAAKbCOamZmZmZn1P1r+AisBFgAKKwAGKhMwAgA0AAAAAQAAEQAPACgEAAAKILIAAAAxHg8AKAUAAAogrwAAADEQDwAoBgAACiCgAAAA/gIrARYACisABiobMAQAgQMAAAMAABEAAm8IAAAKHyBbCgJvCAAAChhbCwJvCQAAChlaG1sMAm8JAAAKHxNaHxRbDSgKAAAKbwsAAApyHQAAcCgNAAAKcw4AAAoTBAAIEwU4/gIAAAAGEwY44AIAAAArBhEGGFgTBhEGBy8UAhEGEQVvDwAACigFAAAGFv4BKwEWABMcERwt2REGEwcrBhEGGFgTBhEGBy8RAhEGEQVvDwAACigFAAAGKwEWABMcERwt3BEGEQdZ"
        . "EwgRCB9GMg4RCCCKAgAA/gIW/gErARYAExwRHC0FOGQCAAARBxEIHltYEwkRBRMKEQUTCysGEQoXWRMKEQoIMRMCEQkRChdZbw8AAAooBQAABisBFgATHBEcLdorBhELF1gTCxELF1gJLxMCEQkRCxdYbw8AAAooBQAABisBFgATHBEcLdgRCxEKWRdYbCMAAAAAAABQQFsTDBEMIzMzMzMzM9M/MiURCGwRDFsjAAAAAAAAckBZKBAAAAojAAAAAAAANkD+Ahb+ASsBFgATHBEcLQU4rgEAABEHEQZYGFsTDREKEQtYF1gYWxMOFRMPOIABAAAVExA4YQEAAAAWExEWExIWExMWExQYExU48QAAABgTFjjNAAAAABEEERYRFW8PAAAKKAYAAAYTFxEXEQQRFhdZERVvDwAACigGAAAGMxgRFxEEERYXWBEVbw8AAAooBgAABv4BKwEWABMcERwtAit8EQ0REFgRFh9DWWwRDFooEQAA"
        . "CmlYExgRDhEPWBEVHw1ZbBEMWigRAAAKaVgTGQIRGBEZbw8AAAooBgAABhMaERcW/gETHBEcLRsAEREXWBMRERoW/gETHBEcLQYRExdYExMAKxYAERIXWBMSERoTHBEcLQYRFBdYExQAABEWGFgTFhEWEQRvCAAAChhZ/gQTHBEcOh3///8RFRhYExURFREEbwkAAAoYWf4EExwRHDr5/v//ERNsIwrXo3A9Cuc/ERFsWjYXERRsIz0K16NwPeo/ERJsWv4CFv4BKwEXABMcERwtDRENEQ5zEgAAChMb3nQAERAXWBMQERAX/gIW/gETHBEcOo7+//8RDxdYEw8RDxf+Ahb+ARMcERw6b/7//wARBgf+BBMcERw6Ev3//wARBRtYEwURBQn+BBMcERw69Pz//wDeFBEEFP4BExwRHC0IEQRvEwAACgDcAH4UAAAKExsrAAARGyoAAABBHAAAAgAAAEcAAAAYAwAAXwMAABQAAAAAAAAA"
        . "GzAGAG8BAAAEAAARAAAoAQAABiYCjmkYLhcCGZooFQAACgIamigVAAAKcxYAAAorCAIXmnMOAAAKAAoAAo5pGP4BEwcRBy07BigXAAAKCwcCF5ooFQAACgIYmigVAAAKFhYGbxgAAApvGQAACgDeEgcU/gETBxEHLQcHbxMAAAoA3AACFppyMQAAcCgHAAAKFv4BEwcRBy13ABmNCAAAARMIEQgWcjsAAHCiEQgXck0AAHCiEQgYcgEAAHCiEQgMFg0rOwAGCAmaKAQAAAYTBBIEKBoAAAoTBxEHLR0SBCgbAAAKHxBiCRdYHw5iYBIEKBwAAApgEwbefQAJF1gNCQiOaf4EEwcRBy25FhMG3mcCFppyYwAAcCgHAAAKLQsGAhaaKAQAAAYrBgYoBwAABgATBRIFKBoAAAoW/gETBxEHLQUWEwbeLxIFKBsAAAofEGISBSgcAAAKYBMG3hkGFP4BEwcRBy0HBm8TAAAKANwmABYTBt4A"
        . "ABEGKgBBTAAAAgAAAEMAAAAhAAAAZAAAABIAAAAAAAAAAgAAAC8AAAAjAQAAUgEAABIAAAAAAAAAAAAAAAEAAABjAQAAZAEAAAcAAAABAAABHgIoHQAACipCU0pCAQABAAAAAAAMAAAAdjQuMC4zMDMxOQAAAAAFAGwAAACIAgAAI34AAPQCAABcAgAAI1N0cmluZ3MAAAAAUAUAAHAAAAAjVVMAwAUAABAAAAAjR1VJRAAAANAFAAAYAQAAI0Jsb2IAAAAAAAAAAgAAAUcVAhQJAAAAAPolMwAWAAABAAAAEAAAAAIAAAAJAAAACAAAAB0AAAACAAAABAAAAAEAAAABAAAAAQAAAAIAAAAAAAoAAQAAAAAABgAyACsACgBbAEwACgBrAEwACgBxAEwABgDMAKwABgDsAKwABgApAQoBBgBZASsACgBsAUwABgCHASsABgDGAbwBBgDcASsABgDrASsABgAFAisACgARAkwACgAkAkwA"
        . "AAAAAAEAAAAAAAEAAQAAABAAGAAAAAUAAQABAAAAAACAAJEgOQAKAAEAUCAAAAAAkQBhABcAAQC0IAAAAACRAGYAFwACAOwgAAAAAJEAeAAdAAMAaCUAAAAAkQB9ABcABQDMJQAAAACRAIQAFwAGAAwmAAAAAJEAigAlAAcAuCkAAAAAkQCQACwACACAKwAAAACGGJUAMgAJAAAAAQCbAAAAAQCbAAAAAQCdAAAAAgChAAAAAQCbAAAAAQCbAAAAAQCdAAAAAQCnACkAlQA2ADEAlQAyADkAlQA7ABEARwFAABEATQFAABEAUwFAAEEAYAFIAEkAcgFOAEkAfAFOAFEAkQFSAFEAowFXAEEAtQFbAFkAywFbACEAlQA7ACEA0wFhAGEA4QFoAGEA5QFoABkAlQBtAGkA9wEyABkA/wFzAHEACwK+ACEAlQBtAHkAGgLDAEkAKQLKAHkAMgLPABkAQQLZABkATQJOABkAUwJOAAkAlQAy"
        . "AC4ACwDvAC4AEwD4AEQAdwCcAN0APAEAAQMAOQABAASAAAAAAAAAAAAAAAAAAAAAABgAAAAEAAAAAAAAAAAAAAABACIAAAAAAAQAAAAAAAAAAAAAAA4ATAAAAAAAAAAAPE1vZHVsZT4AQmlydGhTY2FuLmV4ZQBCaXJ0aFNjYW4AbXNjb3JsaWIAU3lzdGVtAE9iamVjdABTZXRQcm9jZXNzRFBJQXdhcmUAU3lzdGVtLkRyYXdpbmcAQ29sb3IAR29sZABEYXJrAFBvaW50AEJpdG1hcABGaW5kAE9yYW5nZQBXaGl0ZQBXYXRjaABNYWluAC5jdG9yAGMAaW1nAHN0YWdlAGFyZ3MAU3lzdGVtLlJ1bnRpbWUuQ29tcGlsZXJTZXJ2aWNlcwBDb21waWxhdGlvblJlbGF4YXRpb25zQXR0cmlidXRlAFJ1bnRpbWVDb21wYXRpYmlsaXR5QXR0cmlidXRlAFN5c3RlbS5SdW50aW1l"
        . "LkludGVyb3BTZXJ2aWNlcwBEbGxJbXBvcnRBdHRyaWJ1dGUAdXNlcjMyLmRsbABnZXRfUgBnZXRfRwBnZXRfQgBTdHJpbmcAb3BfRXF1YWxpdHkASW1hZ2UAZ2V0X1dpZHRoAGdldF9IZWlnaHQAQXBwRG9tYWluAGdldF9DdXJyZW50RG9tYWluAGdldF9CYXNlRGlyZWN0b3J5AENvbmNhdABTeXN0ZW0uSU8AUGF0aABDb21iaW5lAEdldFBpeGVsAE1hdGgAQWJzAFJvdW5kAElEaXNwb3NhYmxlAERpc3Bvc2UARW1wdHkASW50MzIAUGFyc2UAR3JhcGhpY3MARnJvbUltYWdlAFNpemUAZ2V0X1NpemUAQ29weUZyb21TY3JlZW4AZ2V0X0lzRW1wdHkAZ2V0X1kAZ2V0X1gAAAAAABFiAGkAcgB0AGgAQgB0AG4AAAkuAHAAbgBnAAATdwBhAHQAYwBoAC4AcABuAGcAAAlm"
        . "AGwAbwB3AAARYgBpAHIAdABoAFkAZQBzAAAVYgBpAHIAdABoAE0AbwBkAGEAbAAAC3cAYQB0AGMAaAAAAMsFCARV1C1GjM0q+zlvcH0ACLd6XFYZNOCJAwAAAgiwP19/EdUKOgUAAQIRCQcAAhENEhEOBgABEQ0SEQUAAQgdDgMgAAEEIAEBCAQgAQEOAyAABQMHAQIFAAICDg4DIAAIBAAAEikDIAAOBQACDg4OBiACEQkICAQAAQ0NBSACAQgIAwYRDSQHIAIICAgICAgSEQgICAgICAgNCAgNDQgICAgICAIICAIRDQIhBx0ICAgIEhEICAgICAgIDQgICAgICAgICAgCCAgCEQ0CBAABCA4GAAESPRIlBCAAEUEJIAUBCAgICBFBAyAAAhEHCRIREj0dDggRDRENCAIdDggBAAgAAAAAAB4BAAEAVAIWV3JhcE5vbkV4Y2VwdGlvblRocm93cwEAmDIAAAAAAAAAAAAArjIAAAAg"
        . "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAKAyAAAAAAAAAABfQ29yRXhlTWFpbgBtc2NvcmVlLmRsbAAAAAAA/yUAIEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"
        . "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAgAQAAAAIAAAgBgAAAA4AACAAAAAAAAAAAAAAAAAAAABAAEAAABQAACAAAAAAAAAAAAAAAAAAAABAAEAAABoAACAAAAAAAAAAAAAAAAAAAABAAAAAACAAAAAAAAAAAAAAAAAAAAAAAABAAAAAACQAAAAoEAAAEwCAAAAAAAAAAAAAPBCAADqAQAAAAAAAAAAAABMAjQAAABWAFMAXwBWAEUAUgBTAEkATwBOAF8ASQBOAEYATwAAAAAAvQTv/gAAAQAAAAAAAAAAAAAAAAAAAAAAPwAAAAAAAAAEAAAAAQAAAAAAAAAAAAAAAAAAAEQAAAABAFYAYQByAEYAaQBsAGUASQBuAGYAbwAAAAAAJAAEAAAAVAByAGEAbgBzAGwAYQB0AGkAbwBuAAAAAAAAALAErAEAAAEAUwB0AHIAaQBuAGcARgBpAGwAZQBJAG4AZgBvAAAAiAEAAAEAMAAwADAA"
        . "MAAwADQAYgAwAAAALAACAAEARgBpAGwAZQBEAGUAcwBjAHIAaQBwAHQAaQBvAG4AAAAAACAAAAAwAAgAAQBGAGkAbABlAFYAZQByAHMAaQBvAG4AAAAAADAALgAwAC4AMAAuADAAAAA8AA4AAQBJAG4AdABlAHIAbgBhAGwATgBhAG0AZQAAAEIAaQByAHQAaABTAGMAYQBuAC4AZQB4AGUAAAAoAAIAAQBMAGUAZwBhAGwAQwBvAHAAeQByAGkAZwBoAHQAAAAgAAAARAAOAAEATwByAGkAZwBpAG4AYQBsAEYAaQBsAGUAbgBhAG0AZQAAAEIAaQByAHQAaABTAGMAYQBuAC4AZQB4AGUAAAA0AAgAAQBQAHIAbwBkAHUAYwB0AFYAZQByAHMAaQBvAG4AAAAwAC4AMAAuADAALgAwAAAAOAAIAAEAQQBzAHMAZQBtAGIAbAB5ACAAVgBlAHIAcwBpAG8AbgAAADAALgAwAC4AMAAu"
        . "ADAAAAAAAAAA77u/PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0iVVRGLTgiIHN0YW5kYWxvbmU9InllcyI/Pg0KPGFzc2VtYmx5IHhtbG5zPSJ1cm46c2NoZW1hcy1taWNyb3NvZnQtY29tOmFzbS52MSIgbWFuaWZlc3RWZXJzaW9uPSIxLjAiPg0KICA8YXNzZW1ibHlJZGVudGl0eSB2ZXJzaW9uPSIxLjAuMC4wIiBuYW1lPSJNeUFwcGxpY2F0aW9uLmFwcCIvPg0KICA8dHJ1c3RJbmZvIHhtbG5zPSJ1cm46c2NoZW1hcy1taWNyb3NvZnQtY29tOmFzbS52MiI+DQogICAgPHNlY3VyaXR5Pg0KICAgICAgPHJlcXVlc3RlZFByaXZpbGVnZXMgeG1sbnM9InVybjpzY2hlbWFzLW1pY3Jvc29mdC1jb206YXNtLnYzIj4NCiAgICAgICAgPHJlcXVlc3RlZEV4ZWN1"
        . "dGlvbkxldmVsIGxldmVsPSJhc0ludm9rZXIiIHVpQWNjZXNzPSJmYWxzZSIvPg0KICAgICAgPC9yZXF1ZXN0ZWRQcml2aWxlZ2VzPg0KICAgIDwvc2VjdXJpdHk+DQogIDwvdHJ1c3RJbmZvPg0KPC9hc3NlbWJseT4NCgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"
        . "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAwAAAMAAAAwDIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"
        . "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"
    )
    WriteResource("capture.ps1","cGFyYW0oW2ludF0kWCxbaW50XSRZLFtWYWxpZGF0ZVNldCgndHJhaW4nLCdyZWJpcnRoJywnY29uZmlybScsJ2FkJywnZG9uZScsJ2VuZFBsYXknLCdlbmRNYXJrJyldW3N0cmluZ10kTmFtZSxbaW50XSRXLFtpbnRdJEgpCiRFcnJvckFjdGlvblByZWZlcmVuY2U9J1N0b3AnCkFkZC1UeXBlIC1Bc3NlbWJseU5hbWUgU3lzdGVtLkRyYXdpbmcKQWRkLVR5cGUgLU5hbWUgU2NyZWVuRHBpIC1OYW1lc3BhY2UgQ2FwdHVyZSAtTWVtYmVyRGVmaW5pdGlvbiAnW1N5c3RlbS5SdW50aW1lLkludGVyb3BTZXJ2aWNlcy5EbGxJbXBvcnQoInVzZXIzMi5kbGwiKV0gcHVibGljIHN0YXRpYyBleHRlcm4gYm9vbCBTZXRQcm9jZXNzRFBJQXdhcmUoKTsnClt2b2lkXVtDYXB0dXJlLlNjcmVlbkRwaV06OlNldFByb2Nlc3NEUElBd2FyZSgpCkFkZC1UeXBlIC1OYW1lIFRocmVhZERwaSAtTmFtZXNwYWNlIENhcHR1cmUgLU1lbWJlckRlZmluaXRpb24gJ1tTeXN0ZW0uUnVudGltZS5JbnRlcm9wU2VydmljZXMuRGxsSW1wb3J0KCJ1c2VyMzIuZGxsIildIHB1YmxpYyBzdGF0aWMgZXh0ZXJuIFN5c3RlbS5JbnRQdHIgU2V0VGhyZWFkRHBpQXdhcmVuZXNzQ29udGV4dChTeXN0ZW0uSW50UHRyIGNvbnRleHQpOycKW3ZvaWRdW0NhcHR1cmUuVGhyZWFkRHBpXTo6U2V0VGhyZWFkRHBpQXdhcmVuZXNzQ29udGV4dChbSW50UHRyXSgtNCkpCiRiPVtEcmF3aW5nLkJpdG1hcF06Om5ldygkVywkSCkKJGc9W0RyYXdpbmcuR3JhcGhpY3NdOjpGcm9tSW1hZ2UoJGIpCnRyeSB7CiAgICAkZy5Db3B5RnJvbVNjcmVlbigkWCwkWSwwLDAsJGIuU2l6ZSkKICAgICMgQSBzbWFsbCwgY2VudGVyZWQgc2FtcGxlIGlnbm9yZXMgY2hhbmdpbmcgc2NlbmVyeSBhdCB0aGUgZWRnZXMgb2YgYSBzZWxlY3Rpb24uCiAgICAkY3c9W01hdGhdOjpNaW4oJFcsNDIpCiAgICAkY2g9W01hdGhdOjpNaW4oJEgsMTgpCiAgICAkY3g9W01hdGhdOjpGbG9vcigkVy8yKS1bTWF0aF06OkZsb29yKCRjdy8yKQogICAgJGN5PVtNYXRoXTo6Rmxvb3IoJEgvMiktW01hdGhdOjpGbG9vcigkY2gvMikKICAgICRwYXJ0PSRiLkNsb25lKFtEcmF3aW5nLlJlY3RhbmdsZV06Om5ldygkY3gsJGN5LCRjdywkY2gpLCRiLlBpeGVsRm9ybWF0KQogICAgdHJ5IHsKICAgICAgICAkY29sb3JzPWZvcmVhY2goJHYgaW4gMC4uKCRjaC0xKSl7Zm9yZWFjaCgkdSBpbiAwLi4oJGN3LTEpKXskcGFydC5HZXRQaXhlbCgkdSwkdikuR2V0QnJpZ2h0bmVzcygpfX0KICAgICAgICAkcmFuZ2U9JGNvbG9ycyB8IE1lYXN1cmUtT2JqZWN0IC1NYXhpbXVtIC1NaW5pbXVtCiAgICAgICAgJHBhdGg9Sm9pbi1QYXRoICRQU1NjcmlwdFJvb3QgIiROYW1lLWNvcmUucG5nIgogICAgICAgIGlmKCRyYW5nZS5NYXhpbXVtLSRyYW5nZS5NaW5pbXVtIC1ndCAwLjIyKSB7CiAgICAgICAgICAgICRwYXJ0LlNhdmUoJHBhdGgsW0RyYXdpbmcuSW1hZ2luZy5JbWFnZUZvcm1hdF06OlBuZykKICAgICAgICB9IGVsc2VpZihUZXN0LVBhdGggLUxpdGVyYWxQYXRoICRwYXRoKSB7UmVtb3ZlLUl0ZW0gLUxpdGVyYWxQYXRoICRwYXRofQogICAgfSBmaW5hbGx5IHskcGFydC5EaXNwb3NlKCl9CiAgICAkYi5TYXZlKChKb2luLVBhdGggJFBTU2NyaXB0Um9vdCAiJE5hbWUucG5nIiksW0RyYXdpbmcuSW1hZ2luZy5JbWFnZUZvcm1hdF06OlBuZykKfSBmaW5hbGx5IHsKICAgICRnLkRpc3Bvc2UoKQogICAgJGIuRGlzcG9zZSgpCn0NCg==")
}
WriteResource(name, encoded) {
    if name = "train.png" && FileExist(name)
        return
    data := Buffer(StrLen(encoded)*3//4)
    size := data.Size
    if !DllCall("Crypt32\CryptStringToBinaryW", "Str",encoded, "UInt",0, "UInt",1,
        "Ptr",data.Ptr, "UInt*",&size, "Ptr",0, "Ptr",0)
        throw Error("Không đọc được tài nguyên " name)
    temporary := name "." DllCall("GetCurrentProcessId") ".tmp"
    try {
        file := FileOpen(temporary,"w")
        try {
            if file.RawWrite(data,size) != size
                throw Error("Không lưu được " name)
        } finally {
            file.Close()
        }
        FileMove temporary,name,1
    } finally {
        if FileExist(temporary)
            FileDelete temporary
    }
}
















