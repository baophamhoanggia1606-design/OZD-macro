#Requires AutoHotkey v2.0
#SingleInstance Force
dataDir := EnvGet("LOCALAPPDATA") "\RobloxLuyen"
DirCreate dataDir
SetWorkingDir dataDir
InstallResources()
CoordMode "Mouse", "Client"
CoordMode "Pixel", "Client"
trainInterval := 70
running := false
waiting := ""
locked := Map()
modes := Map()
switches := Map()
picking := ""
selection := 0
panel := Gui(, "OZD 1.1")
panel.BackColor := "000000"
panel.SetFont("s23 Bold c25D8EF","Segoe UI")
panel.AddText("x0 y2 w704 h46 Center","OZD 1.1")
mainTab := Action("x28 y50 w82 h28","Main","212121","FFFFFF",SelectPage.Bind("Main"))
creditTab := Action("x112 y50 w82 h28","Credit","212121","FFFFFF",SelectPage.Bind("Credit"))
panel.SetFont("s10 Norm cCEDEE4")
footer := panel.AddText("x28 y594 w648 h27 Center","Hãy đặt ngôn ngữ trong game thành tiếng Anh (English).")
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
Card(28,261,250,284,20)
Heading(48,279,"Chế độ tự động")
for row, item in [["train","Tự click luyện"],["ad","Xem quảng cáo"],["rebirth","Tự Rebirth"]] {
    key := item[1], y := 329 + (row-1)*54
    modes[key] := IniRead("positions.ini","modes",key,key="train" ? 1 : 0) = 1
    panel.SetFont("s11 Norm cE8F0F5")
    panel.AddText("x48 y" y " w140 h34 +0x200 Background000000",item[2])
    switches[key] := Action("x189 y" y " w72 h34","","344454","FFFFFF",ToggleMode.Bind(key))
    PaintSwitch(key)
}
Card(290,261,386,284,20)
Heading(306,279,"Vị trí trong game")
panel.SetFont("s10 Norm cB3C4D2")
panel.AddText("x305 y314 w127 h24 Background000000","Kéo chọn vùng")
panel.AddText("x440 y314 w71 h24 Center Background000000","X")
panel.AddText("x519 y314 w71 h24 Center Background000000","Y")
coordFields := Map()
for i, item in [["train","Click luyện"],["rebirth","Rebirth"],["confirm","Confirm"],["ad","WATCH AD"],["done","Đóng quảng cáo ×"]] {
    by := 342 + (i-1)*39
    Action("x302 y" by " w134 h32",item[2],"243942","FFFFFF",Pick.Bind(item[1]))
    panel.SetFont("s10 Norm c131A22")
    ex := panel.AddEdit("x440 y" by " w71 h32 Center -Multi")
    ey := panel.AddEdit("x519 y" by " w71 h32 Center -Multi")
    coordFields[item[1]] := [ex,ey]
    LoadPoint(item[1])
    Action("x598 y" by " w62 h32","Lưu","124553","FFFFFF",SavePoint.Bind(item[1]))
}
panel.SetFont("s9 Norm c9FAEBF")
panel.AddText("x28 y564 w648 h27","F8   Bật / tạm dừng trong Roblox                         F9   Thoát")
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
panel.Show("w704 h630")
LoadPoint(key) {
    x := IniRead("positions.ini",key,"screenX","")
    y := IniRead("positions.ini",key,"screenY","")
    if !IsInteger(x) || !IsInteger(y) {
        ; Older versions stored only client coordinates.
        x := IniRead("positions.ini",key,"x","")
        y := IniRead("positions.ini",key,"y","")
        hwnd := WinExist("ahk_exe RobloxPlayerBeta.exe")
        if IsInteger(x) && IsInteger(y) && hwnd {
            try {
                WinGetClientPos &left,&top,,,hwnd
                x += left, y += top
            } catch TargetError {
                x := y := ""
            }
        } else
            x := y := ""
    }
    coordFields[key][1].Value := x
    coordFields[key][2].Value := y
}
SavePoint(key,*) {
    x := Trim(coordFields[key][1].Value), y := Trim(coordFields[key][2].Value)
    if !RegExMatch(x,"^-?\d{1,7}$") || !RegExMatch(y,"^-?\d{1,7}$") {
        status.Text := "Nhập đủ X và Y bằng số nguyên, rồi bấm Lưu."
        return
    }
    StopGame()
    if !FocusGame()
        return
    try {
        if !GameRect(&left,&top,&w,&h)
            return
        sw := IniRead("positions.ini",key,"sampleW",44)
        sh := IniRead("positions.ini",key,"sampleH",16)
        sx := x-sw//2, sy := y-sh//2
        if sx < left || sy < top || sx+sw > left+w || sy+sh > top+h {
            status.Text := "Vùng quanh X, Y nằm ngoài cửa sổ Roblox. Hãy chỉnh tọa độ."
            return
        }
        Learn(key,sx,sy,sw,sh)
    } finally {
        panel.Show()
    }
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
    if !modes[k] && ((k = "ad" && (waiting = "ad" || waiting = "closing")) || (k = "rebirth" && InStr(waiting,"birth")))
        waiting := ""
    if locked.Has(k)
        locked.Delete(k)
    status.Text := "Đã lưu chế độ."
}
StartGame(*) {
    global running, picking
    if running
        return
    picking := ""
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
    SetTimer Monitor, trainInterval
}
StopGame(*) {
    global running, picking
    picking := ""
    ToolTip()
    running := false
    SetTimer Monitor, 0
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
Pick(k,*) {
    global picking, selection
    StopGame()
    ClearPicker()
    if !FocusGame()
        return
    picking := k
    selection := {down:false, edges:[]}
    Loop 4 {
        edge := Gui("-Caption +ToolWindow +AlwaysOnTop -DPIScale +E0x20 +E0x08000000")
        edge.BackColor := "25D8EF"
        selection.edges.Push(edge)
    }
    TrackPicker()
    SetTimer TrackPicker, 25
}
ClearPicker() {
    global picking, selection
    SetTimer TrackPicker, 0
    if selection
        for edge in selection.edges
            edge.Destroy()
    selection := 0
    picking := ""
    ToolTip()
}
TrackPicker() {
    global selection
    if !selection || !picking || !GameRect(&gx,&gy,&gw,&gh) {
        ClearPicker()
        return
    }
    CoordMode "Mouse","Screen"
    CoordMode "ToolTip","Screen"
    MouseGetPos &mx,&my
    label := Format("X: {}   Y: {}",mx,my)
    if selection.down {
        rect := PickRect(selection.x,selection.y,mx,my,gx,gy,gw,gh)
        for i, box in [[rect.x,rect.y,rect.w,2],[rect.x,rect.y+rect.h-1,rect.w,2],
            [rect.x,rect.y,2,rect.h],[rect.x+rect.w-1,rect.y,2,rect.h]] {
            selection.edges[i].Show(Format("NA x{} y{} w{} h{}",box*))
        }
        label .= Format("   |   {} × {} px",rect.w,rect.h)
    } else
        label .= "   |   Kéo để chọn · Esc để hủy"
    ToolTip label,mx+18,my+24
}
PickRect(ax,ay,bx,by,gx,gy,gw,gh) {
    left := Max(gx,Min(ax,bx)), top := Max(gy,Min(ay,by))
    right := Min(gx+gw-1,Max(ax,bx)), bottom := Min(gy+gh-1,Max(ay,by))
    return {x:left,y:top,w:Max(1,right-left+1),h:Max(1,bottom-top+1)}
}
#HotIf picking != "" && WinActive("ahk_exe RobloxPlayerBeta.exe")
LButton::{
    global selection
    CoordMode "Mouse","Screen"
    MouseGetPos &ax,&ay
    if !GameRect(&gx,&gy,&gw,&gh) || ax<gx || ay<gy || ax>=gx+gw || ay>=gy+gh
        return
    selection.x := ax, selection.y := ay, selection.down := true
    KeyWait "LButton"
    if !selection || !picking || !GameRect(&gx,&gy,&gw,&gh)
        return
    MouseGetPos &bx,&by
    rect := PickRect(ax,ay,bx,by,gx,gy,gw,gh)
    k := picking
    ClearPicker()
    if rect.w < 4 || rect.h < 4
        status.Text := "Vùng quá nhỏ. Hãy kéo chuột để khoanh vùng."
    else
        Learn(k,rect.x,rect.y,rect.w,rect.h)
    panel.Show()
}
Esc::{
    ClearPicker()
    panel.Show()
}
#HotIf
F9::ExitApp
#HotIf WinActive("ahk_exe RobloxPlayerBeta.exe") || WinActive("ahk_id " panel.Hwnd)
F1::StartGame()
F2::StopGame()
F3::ResetGame()
#HotIf WinActive("ahk_exe RobloxPlayerBeta.exe")
F10::Pick("done")
F8::running ? StopGame() : StartGame()
#HotIf
Learn(name,sx,sy,sw,sh) {
    global running
    running := false
    SetTimer Monitor, 0
    ToolTip()
    if !GameRect(&left,&top,&w,&h)
        return
    CoordMode "Mouse", "Screen"
    x := sx-left+sw//2, y := sy-top+sh//2
    if x < 0 || y < 0 || x >= w || y >= h
        return
    ; Capture the idle button appearance, which is what the macro searches for.
    MouseMove left + (x < w//2 ? 3*w//4 : w//4), top + h//2, 0
    Sleep 200
    if !WinActive("ahk_exe RobloxPlayerBeta.exe")
        return
    cmd := "powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "
        . Chr(34) A_WorkingDir "\capture.ps1" Chr(34) " " sx " " sy " " name " " sw " " sh
    if RunWait(cmd,, "Hide") {
        status.Text := "Chưa lưu được mẫu. Hãy thử lại."
        return
    }
    if name = "rebirth"
        IniWrite (y < h*.83 ? "dialog" : "entry"),"positions.ini",name,"location"
    IniWrite sw,"positions.ini",name,"sampleW"
    IniWrite sh,"positions.ini",name,"sampleH"
    IniWrite x, "positions.ini", name, "x"
    IniWrite y, "positions.ini", name, "y"
    IniWrite w,"positions.ini",name,"width"
    IniWrite h,"positions.ini",name,"height"
    IniWrite sx+sw//2,"positions.ini",name,"screenX"
    IniWrite sy+sh//2,"positions.ini",name,"screenY"
    LoadPoint(name)
    matched := false
    try matched := MatchSaved(name,&mx,&my)
    catch OSError
        matched := false
    if matched
        status.Text := "Đã lưu và nhận ra vùng. Bật chế độ cần dùng rồi nhấn F1."
    else
        status.Text := "Đã lưu nhưng chưa khớp. Kéo lại quanh chữ đang hiện hoặc chỉnh X, Y."
}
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
FindPreset(asset, left, top, right, bottom, dx, dy, &x, &y) {
    if !GameRect(&sx,&sy,&w,&h)
        return false
    if !ImageSearch(&px,&py,Floor(left*w),Floor(top*h),Floor(right*w),Floor(bottom*h),"*18 " asset ".png")
        return false
    x := px + dx, y := py + dy
    return true
}
AdFinished() {
    if !FindPreset("playAd",0.65,0.64,0.95,0.90,9,9,&px,&py)
        return false
    return ImageSearch(&x,&y,px-80,py+12,px,py+36,"*18 endDot.png")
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
    hwnd := WinActive("ahk_exe RobloxPlayerBeta.exe")
    if !running || !modes[mode] || !hwnd
        return false
    Critical "On"
    try {
        MouseMove x,y,0
        if mode = "rebirth" {
            Sleep 35
            if !WinActive("ahk_id " hwnd)
                return false
            SendMode "Event"
            MouseMove 4,1,0,"R"
            Sleep 35
            if !WinActive("ahk_id " hwnd)
                return false
            MouseMove -4,-1,0,"R"
        }
        if mode != "train"
            Sleep 75
        if !running || !modes[mode] || !WinActive("ahk_id " hwnd)
            return false
        try {
            SendEvent "{LButton down}"
            Sleep mode = "train" ? 25 : 85
        } finally {
            SendEvent "{LButton up}"
        }
    } finally {
        Critical "Off"
    }
    return true
}
SavedDialogRebirth(&x,&y) {
    return IniRead("positions.ini","rebirth","location","entry") = "dialog"
        && MatchSaved("rebirth",&x,&y)
}
ReadRebirthStep(&x,&y,&seen) {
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
Monitor() {
    if !running
        return
    try {
        if !GameRect(&sx,&sy,&w,&h) {
            StopGame()
            status.Text := "Tạm dừng · Quay lại Roblox rồi nhấn F1."
            return
        }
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
    if waiting = "ad" || waiting = "closing" {
        ; Allow the player time to open before treating visible HUD as a return.
        if !locked.Has("ad")
            locked["ad"] := A_TickCount
        elapsed := A_TickCount - locked["ad"]
        if elapsed < 1200
            return
        if Locate("done",&x,&y) {
            if (waiting = "closing" || AdFinished()) && PressGame(x,y,"ad") {
                waiting := "closing"
                locked["ad"] := A_TickCount
            }
            return
        }
        if !adUnavailable && !TrainingVisible(&tx,&ty) && !Locate("rebirth",&x,&y)
            && !(elapsed >= 8000 && Locate("ad",&x,&y))
            return
        waiting := ""
        if adUnavailable
            locked.Delete("ad")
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
            if !locked.Has(name) || (name = "ad" && A_TickCount - locked[name] >= 8000) {
                if !PressGame(x,y,name)
                    return
                locked[name] := A_TickCount
                waiting := name = "ad" ? "ad" : "birthModal"
                if name = "ad"
                    status.Text := "Đã bấm WATCH AD · Đang chờ video."
                return
            }
        } else if name = "rebirth" && locked.Has(name)
            locked.Delete(name)
    }

    if running && waiting = "" && modes["train"] && TrainingVisible(&tx,&ty)
        PressGame(tx,ty,"train")
}
InstallResources() {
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
    WriteResource("capture.ps1","cGFyYW0oW2ludF0kWCxbaW50XSRZLFtWYWxpZGF0ZVNldCgndHJhaW4nLCdyZWJpcnRoJywnY29uZmlybScsJ2FkJywnZG9uZScpXVtzdHJpbmddJE5hbWUsW2ludF0kVyxbaW50XSRIKQokRXJyb3JBY3Rpb25QcmVmZXJlbmNlPSdTdG9wJwpBZGQtVHlwZSAtQXNzZW1ibHlOYW1lIFN5c3RlbS5EcmF3aW5nCkFkZC1UeXBlIC1OYW1lIFNjcmVlbkRwaSAtTmFtZXNwYWNlIENhcHR1cmUgLU1lbWJlckRlZmluaXRpb24gJ1tTeXN0ZW0uUnVudGltZS5JbnRlcm9wU2VydmljZXMuRGxsSW1wb3J0KCJ1c2VyMzIuZGxsIildIHB1YmxpYyBzdGF0aWMgZXh0ZXJuIGJvb2wgU2V0UHJvY2Vzc0RQSUF3YXJlKCk7Jwpbdm9pZF1bQ2FwdHVyZS5TY3JlZW5EcGldOjpTZXRQcm9jZXNzRFBJQXdhcmUoKQpBZGQtVHlwZSAtTmFtZSBUaHJlYWREcGkgLU5hbWVzcGFjZSBDYXB0dXJlIC1NZW1iZXJEZWZpbml0aW9uICdbU3lzdGVtLlJ1bnRpbWUuSW50ZXJvcFNlcnZpY2VzLkRsbEltcG9ydCgidXNlcjMyLmRsbCIpXSBwdWJsaWMgc3RhdGljIGV4dGVybiBTeXN0ZW0uSW50UHRyIFNldFRocmVhZERwaUF3YXJlbmVzc0NvbnRleHQoU3lzdGVtLkludFB0ciBjb250ZXh0KTsnClt2b2lkXVtDYXB0dXJlLlRocmVhZERwaV06OlNldFRocmVhZERwaUF3YXJlbmVzc0NvbnRleHQoW0ludFB0cl0oLTQpKQokYj1bRHJhd2luZy5CaXRtYXBdOjpuZXcoJFcsJEgpCiRnPVtEcmF3aW5nLkdyYXBoaWNzXTo6RnJvbUltYWdlKCRiKQp0cnkgewogICAgJGcuQ29weUZyb21TY3JlZW4oJFgsJFksMCwwLCRiLlNpemUpCiAgICAjIEEgc21hbGwsIGNlbnRlcmVkIHNhbXBsZSBpZ25vcmVzIGNoYW5naW5nIHNjZW5lcnkgYXQgdGhlIGVkZ2VzIG9mIGEgc2VsZWN0aW9uLgogICAgJGN3PVtNYXRoXTo6TWluKCRXLDQyKQogICAgJGNoPVtNYXRoXTo6TWluKCRILDE4KQogICAgJGN4PVtNYXRoXTo6Rmxvb3IoJFcvMiktW01hdGhdOjpGbG9vcigkY3cvMikKICAgICRjeT1bTWF0aF06OkZsb29yKCRILzIpLVtNYXRoXTo6Rmxvb3IoJGNoLzIpCiAgICAkcGFydD0kYi5DbG9uZShbRHJhd2luZy5SZWN0YW5nbGVdOjpuZXcoJGN4LCRjeSwkY3csJGNoKSwkYi5QaXhlbEZvcm1hdCkKICAgIHRyeSB7CiAgICAgICAgJGNvbG9ycz1mb3JlYWNoKCR2IGluIDAuLigkY2gtMSkpe2ZvcmVhY2goJHUgaW4gMC4uKCRjdy0xKSl7JHBhcnQuR2V0UGl4ZWwoJHUsJHYpLkdldEJyaWdodG5lc3MoKX19CiAgICAgICAgJHJhbmdlPSRjb2xvcnMgfCBNZWFzdXJlLU9iamVjdCAtTWF4aW11bSAtTWluaW11bQogICAgICAgICRwYXRoPUpvaW4tUGF0aCAkUFNTY3JpcHRSb290ICIkTmFtZS1jb3JlLnBuZyIKICAgICAgICBpZigkcmFuZ2UuTWF4aW11bS0kcmFuZ2UuTWluaW11bSAtZ3QgMC4yMikgewogICAgICAgICAgICAkcGFydC5TYXZlKCRwYXRoLFtEcmF3aW5nLkltYWdpbmcuSW1hZ2VGb3JtYXRdOjpQbmcpCiAgICAgICAgfSBlbHNlaWYoVGVzdC1QYXRoIC1MaXRlcmFsUGF0aCAkcGF0aCkge1JlbW92ZS1JdGVtIC1MaXRlcmFsUGF0aCAkcGF0aH0KICAgIH0gZmluYWxseSB7JHBhcnQuRGlzcG9zZSgpfQogICAgJGIuU2F2ZSgoSm9pbi1QYXRoICRQU1NjcmlwdFJvb3QgIiROYW1lLnBuZyIpLFtEcmF3aW5nLkltYWdpbmcuSW1hZ2VGb3JtYXRdOjpQbmcpCn0gZmluYWxseSB7CiAgICAkZy5EaXNwb3NlKCkKICAgICRiLkRpc3Bvc2UoKQp9DQo=")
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














