pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
--init
poke(0x5f5c,255)

function _init()
 state="title"
 
 titlemove=false
 
 ststage=1
 
 movetimer=30

 blink_g=11
 blink_g_i=1
 blinkframe=0
 blinkspeed=3
 
 t=0

 tt=0
 ct=0
 
 titx=0
 
 pl={
  sp=1,
  x=56,
  y=48,
  w=8,
  h=8,
  flp=false,
  dx=0,
  dy=0,
  max_dx=1.6,
  max_dy=4.8,
  acc=0.5,
  boost=4.5,
  running=false,
  dashing=false,
  dashcount=0,
  dashcool=0,
  jumping=false,
  jumpcount=0,
  falling=false,
  dir=1,
  landed=false,
  kick=false,
  kicktype=0,
  stance=1,
  attime=0,
  atcool=0,
  upg=0,
  upgt=false,
  hp=5,
  alive=true,
  gravity=0.4,
  dmgd=false,
  dmgtime=0,
  invul=0,
  gend=false,
  frame=1,
  ani={},
  cpx=19,
  cpy=13,
  lcpx=19,
  lcpy=13,
  cpact=false
 }

 cpsp=240
 cpframe=1
 
 friction=0.85
	
	camx=0
	camy=0
	shaketime=0
	shakepower=0
	
	hstop=0
	
	enemies={}
	
	ptcls={}
	
	circs={}
	
	clouds={}
	
	kicks={}
	
	items={}
	orb_x=split("272,360,40,400,708")
	orb_y=split("14,144,100,20,72")
	key=split("0,0,0,0,0,0")
	ckey=split("false,false,false,false,false,false")
	key_x=split("268,784,592,144,536,428")
	key_y=split("38,70,174,22,206,230")
	
	titlsp=1
	titlan={2,3,4,5,6,7,8,9,10,11,12}
	titlfr=1
	
	door_x=split("448,448")
	door_y=split("104,152")
	exit_x=split("448,448")
	exit_y=split("152,104")
	doors={}
	amove_can=false
	atime=101
	vd_now=0
	
	en={
	 [1]={
   x=split("304,280,664,816,560,592,44,72"),
   y=split("16,104,104,24,208,208,176,232")
	 },
	 
	 [2]={
   x=split("336,552,688,840,856,544,592,92"),
   y=split("16,104,48,24,104,232,232,200")
	 },
	 
	 [3]={
	  x=split("324,576,580,576,320,280,296,324"),
   y=split("48,40,56,72,208,192,176,160")
	 },
	 
	 [4]={
	  x=split("536,524,712,736,332,304,288,68"),
	  y=split("80,88,16,8,176,152,208,176")
	 },
	 
		[5]={
	  x=split("840,808,840,808,488,96,528,52"),
	  y=split("172,180,204,212,16,196,16,172")
	 },
	       
	 [6]={
	  x=split("704,704,704,704,824,456,552,504"),
	  y=split("216,200,184,168,232,40,56,48")
	 }
	}
	
	boss=false
	cboss=false
	
	map_start=0
 map_end=896
 map_top=0
 map_bottom=256
end
-->8
--update
function _update()
 t+=1
 doblink()
 if state=="title" then
  update_title()
 elseif state=="game" then
  update_game()
 end
end

function update_title()
 tt=time()
	if t==1 then
	 for k=0,8 do
			cloud_spawn(1,camx+rnd(128),camy+rnd(120)-8,32+rnd(32),1+rnd(4))
	  cloud_spawn(2,camx+rnd(128),camy+rnd(120)-8,32+rnd(8),1+rnd(1))
	 end
	end
 cloud_update()
 
 titx-=1.1
 if titx<-127 then
  titx=0
 end
 
 titlfr+=0.5
 if flr(titlfr)>#titlan then
  titlfr=1
 end
 titlsp=titlan[flr(titlfr)]
 
 if movetimer==30
 and btnp(🅾️) then
  titlemove=true
  sfx(4)
 end
 
 if titlemove then
  movetimer-=1
  if movetimer<0 then
   movetimer=0
	  state="game"
	  initialize_camera()
	  for i=1,2 do
			 door_spawn(door_x[i]-4,door_y[i]-8)
			end
						
		 for h=3,8 do
 			item_spawn(h,key_x[h-2],key_y[h-2])
			end
			
			item_spawn(3,552,22)
			item_spawn(4,784,230)
			
			for l=1,5 do
			 item_spawn(2,orb_x[l],orb_y[l])
			end
			
			spawn_control()
	 end
 end
end

function update_game()
 celx=flr((pl.x+3)/8)
 cely=flr((pl.y+4)/8)
 plb=mget(celx,cely)
  
 door_update()
 vgnt_and_door()
 area_move()
 checkpoint()
 death()
 update_upg()
 if boss then
  lst()
 end
 
 if hstop>0 then
  if not pl.gend then
   hstop-=1
  end
 else
  ct=time()-tt
  if newcamx==camx and newcamy==camy then
   if pl.alive then
 		 pl_update()
 		end
		 pl_animate()
		 enemy_update()
		 kick_update()
		 foreach(ptcls,update_ptcl)
		 circ_update()
		 item_update()
		 cloud_update()
		end
	end
end

function lst()
  for e in all(enemies) do
   del(enemies,e)
  end
  
  for i in all(items) do
   del(items,i)
  end
  
  mset(16,18,143)
  
  for i=1,10 do
   enemy_spawn(7,152,144+i*8)
   enemy_spawn(8,152+i*8,144)
  end
  
  mset(17,19,252)
  boss=false
end

function gend()
 if pl.gend then
  hstop=1
 end
end

function update_upg()
 if upgt then
  hstop=1
  if btnp(❎) then
   upgt=false
  end
 end
end

function checkpoint()
 if plb==253 then
  pl.cpx=celx
  pl.cpy=cely
  mset(pl.lcpx,pl.lcpy,253)
  mset(pl.cpx,pl.cpy,240)
  pl.cpact=false
  pl.lcpx=pl.cpx
  pl.lcpy=pl.cpy
  pl.cpact=true
  if pl.hp!=5 then
   pl.hp=5
   spawn_control()
  end
  sfx(9)
 end
 
 if plb==240 then
  if pl.hp!=5 then
   pl.hp=5
   spawn_control()
   sfx(9)
  end
 end
 
 if pl.cpact then
  local cpani={240,241,242,243,244,245,246,247}
  
  cpframe+=0.5
  if flr(cpframe)>#cpani then
   cpframe=1
  end
  
  cpsp=cpani[flr(cpframe)]
  add_ptcl(8,rnd(11)+(pl.lcpx*8)-2,(pl.lcpy*8)+3)
 end
end

function death()
 if pl.hp<1 and pl.alive then
  pl.alive=false
  pl.jumpcount=1
  pl.invul=0
  hstop=4
  camera_shake(2,2)
 end
 
 if not pl.alive and btnp(🅾️) then
  pl.x=pl.cpx*8
  pl.y=pl.cpy*8
  pl.invul=30
  pl.hp=5
  pl.dmgd=false
  pl.alive=true
  pl.dx=0
  pl.dy=5
  
  spawn_control()
 end
end

function doblink()
 local g_seq={3,11,7,11}
 blinkframe+=1
 if blinkframe>blinkspeed then
   blinkframe=0
   blink_g_i+=1
   if blink_g_i>#g_seq then
     blink_g_i=1
   end
   blink_g=g_seq[blink_g_i]
 end
 
 if titlemove then
  blinkspeed=0.3
 end
end

function camera_shake(stime,spower)
 shaketime=stime
 shakepower=spower
end

function initialize_camera()
 camx=flr(pl.x/128)*128
 camy=flr(pl.y/128)*128
 
 newcamx=camx
 newcamy=camy
end

function animate_camera()
 if shaketime>0 then
  camx+=rnd(shakepower)-shakepower
  camy+=rnd(shakepower)-shakepower
  shaketime-=1
  if shaketime==0 then
   initialize_camera()
  end
 else  
  newcamx=flr(pl.x/128)*128
  newcamy=flr(pl.y/128)*128
  
  local vx=newcamx-camx
  local vy=newcamy-camy
  
  if newcamx!=camx then
   camx+=4*sgn(vx)
  end
  
  if newcamy!=camy then
   camy+=4*sgn(vy)
  end  
 end
 
 camera(camx,camy)
end

function spawn_control()
 for e in all(enemies) do
  del(enemies,e)
 end
 
 if not cboss then
	 for j=1,6 do
	  for i=1,8 do
		  enemy_spawn(j,en[j].x[i],en[j].y[i])
		 end
		end
	else
	 for k=1,10 do
   enemy_spawn(7,152,144+k*8)
   enemy_spawn(8,152+k*8,144)
  end
	end
end


function add_ptcl(ptype,x,y)
 local p={}
 p.x=x
 p.y=y
 p.type=ptype
 
 if p.type==1 then
	 p.r=rnd()*2
	 p.vx=rnd()*2-1
	 p.vy=rnd()*2-1
	 p.life=rnd()*8+8
	 p.color=rnd()*2+9
	elseif p.type==2 then
	 p.r=rnd()*2+0.5
	 p.vx=4
	 p.vy=0
	 p.life=5
	 p.color=rnd()*2+6
	elseif p.type==3 then
	 p.r=rnd()+0.5
	 p.vx=rnd(1)-2.5
	 p.vy=rnd()+0.2
	 p.life=5
	 p.color=rnd()*2+5
	elseif p.type==4 then
	 p.r=rnd()+0.5
	 p.vx=rnd(1)+1.5
	 p.vy=rnd()+0.2
	 p.life=5
	 p.color=rnd()*2+5
	elseif p.type==8 then
	 p.r=rnd()*2
	 p.vx=0
	 p.vy=-0.4
	 p.life=rnd()*8+8
	 p.color=rnd()*2+9
	elseif p.type==9 then
	 p.r=rnd()*2
	 p.vx=0
	 p.vy=-0.4
	 p.life=rnd()*10+12
	 p.color=rnd()*2+10
	elseif p.type==10 then
	 p.r=rnd()*2
	 p.vx=0
	 p.vy=-0.4
	 p.life=rnd()*10+12
	 p.color=rnd()*2+9
 end
 
 add(ptcls,p)
end

function update_ptcl(p)
 if p.type==1
 or p.type==3
 or p.type==4
 or p.type==8
 or p.type==9
 or p.type==10 then
  p.x+=p.vx
  p.y+=p.vy
 elseif p.type==2 then
  if pl.flp then
   p.x+=p.vx
   p.y+=p.vy
  else
   p.x-=p.vx
   p.y-=p.vy
  end
 end
 
 p.life-=1
 if p.life<1 then
  del(ptcls,p)
 end
end

function cloud_spawn(id,x,y,w,spd)
 local cl={}
 cl.type=id
 cl.x=x
 cl.y=y
 cl.w=w
 cl.spd=spd
 
 if cl.type==1 then
  cl.col=7
 elseif cl.type==2 then
  cl.col=6
 end
 
 add(clouds,cl)
end

function cloud_update()
 for cl in all(clouds) do
  if state=="title" then
   cl.x-=cl.spd
   if cl.x+cl.w<0 then
	   cl.x=128
	   cl.y=rnd(120)-8
	  end
  elseif state=="game" then
	  cl.x+=cl.spd
	  if cl.x>camx+130 then
	   cl.x=camx-cl.w
	   cl.y=camy+rnd(120)-8
	  end
	 end
 end
end

function circ_spawn(id,cx,cy)
 local c={}
  c.type=id
  c.x=cx
  c.y=cy
  c.life=4
  c.frame=1
  c.ani={}
  
  if c.type==1 then
   c.sp=196
   c.ani={196,197,198,199}
  elseif c.type==2 then
   c.sp=196
   c.ani={196,197,198,199}
	 end
	 
	 add(circs,c)
end

function circ_update()
 for c in all(circs) do  
  c.life-=1
  if c.life<=0 then
   del(circs,c)
  end
  
  c.frame+=1
  if flr(c.frame)>#c.ani then
    c.frame=1
  end
  
  c.sp=c.ani[flr(c.frame)]
 end
end

function door_spawn(x,y)
 local d={}
  d.x=x
  d.y=y
  d.w=16
  d.h=16
  d.frame=1
  d.state=nil
  d.place=nil
  d.sp=44
  d.ani={44,45,46,47}
 
 add(doors,d)
end

function door_update()
 for d in all(doors) do
  if objcol(pl,d) then
		 if d.state=="open" then
		  d.frame+=1
			 if flr(d.frame)>#d.ani then
		   d.frame=#d.ani
		  end
		 elseif d.state=="close" then
		  d.frame-=1
			 if flr(d.frame)<1 then
		   d.frame=1
		  end
		 end
		  
		 d.sp=d.ani[flr(d.frame)]
		end
	end
end

function area_move()
 if atime<=100 then
  atime+=1
 end
 
 if atime==5 then
  sfx(6)
 elseif atime<15 then
  vd_now=1
 elseif atime==16 then
  sfx(5)
 elseif atime==19 then
  pl.x=door_x[ststage]
	 pl.y=door_y[ststage]
 elseif atime==30 then	 
	 pl.x=exit_x[ststage]
	 pl.y=exit_y[ststage]
	 if ststage==1 then ststage=2
	 elseif ststage==2 then ststage=1
	 end
	 pl.dx=0
	 pl.dy=0
	elseif atime<65 then
	 vd_now=2
 elseif atime==67 then
  sfx(06)
 elseif atime<80 then
  vd_now=3
 elseif atime==82 then
  sfx(05)
 elseif atime<95 then
  vd_now=4
	end
end

function vgnt_and_door()
 for d in all(doors) do
		if vd_now==0 then
	  d.state="close"
	  d.place="behind"
		elseif vd_now==1 then
		 d.state="open"
		elseif vd_now==2 then
		 d.place="front"
		 d.state="close"
		elseif vd_now==3 then
		 d.state="open"
		elseif vd_now==4 then
		 d.place="behind"
		 d.state="close"
		end
	end
end
-->8
--draw
function _draw() 
 if state=="title" then
   draw_title()
 elseif state=="game" then
   draw_game()
 end
end

function draw_title()
 cls(12)
 
 for cl in all(clouds) do
  rectfill(cl.x,cl.y,cl.x+cl.w,cl.y+4+(1-cl.w/64)*12,cl.col)
 end
 
 pal(14,0)
 map(112,16,titx,0,16,16)
 map(112,16,titx+128,0,16,16)
 sspr(0,64,91,32,9,20,110,38)
 pal()
 
 outline(titlsp,58,104,1,1,false)
 spr(titlsp,58,104)
 
 sprint("press 🅾️ to start",30,76,blink_g,1)
 sprint("ver.",3,3,7)
 sprint("1.0",19,3,10)
 sprint("2023 / 07 / 29",70,3,7)
 sprint("made by",54,119,7)
 sprint("ruvalolowa",86,119,10)
end

function draw_game()
 local bcol={11,7,11,3}
 local ccol={9,2,8,2}
 local dcol={2,8,2,9}
 
 if camy<20 then
  cls(12)
 else
  cls(5)
 end
 animate_camera()
 
 if ststage==1 then
  for cl in all(clouds) do
   rectfill(cl.x,cl.y,cl.x+cl.w,cl.y+4+(1-cl.w/64)*12,cl.col)
  end
 elseif ststage==2 then
  for i=0,7 do
   map(112,0,128*i,128,16,16)
  end
 end
 
 pal(14,0)
 map(0,0,0,0)
 sprint("🅾️ jump",214,100,7)
 sprint("checkpoint",136,96,7)
 sprint("⬆️ enter",436,88,7)

 for d in all(doors) do
  if d.place=="behind" then
   sspr((d.sp%16)*8,flr(d.sp/16)*8,8,8,d.x,d.y,d.w,d.h)
  end
 end
 pal()
 
 if pl.cpact then
  pal(1,0)
  spr(cpsp,pl.lcpx*8,pl.lcpy*8)
  pal()
 end
  
 for k=1,6 do
  if collide_map(pl,"left",5) or collide_map(pl,"right",5) then
		 if ckey[k] then
		  sprint("❎",flr(pl.x-13),flr(pl.y-7),8)
	   sprint("unlock",flr(pl.x-4),flr(pl.y-7),10)
	  end
  end
 end
 
 for e in all(enemies) do
		outline(e.sp,e.x,e.y,1,1,e.flp)
	 if e.type==2 then
	  pal(11,12)
	  pal(3,1)
	  spr(e.sp,e.x,e.y,1,1,e.flp)
	  pal()
	 elseif e.type==7 or e.type==8 then
	  pal(1,ccol[blink_g_i])
	  pal(2,dcol[blink_g_i])
	  spr(e.sp,e.x,e.y,1,1,e.flp)
	  pal()
	 else
	  spr(e.sp,e.x,e.y,1,1,e.flp)
	 end
 end
 
 for i in all(items) do
  outline(i.sp,i.x,i.y,1,1)
	 if i.type==4 or i.type==5 or i.type==6 or i.type==7 or i.type==8 then
	  pal(10,i.col1)
	  pal(9,i.col2)
	 end
  spr(i.sp,i.x,i.y,1,1)
 end
 
 for c in all(circs) do
  for i=0,15 do
   pal(i,blink_g)
  end
  spr(c.sp,c.x,c.y,1,1,false)
  pal()
 end

	if pl.invul<=0 then
	 outline(pl.sp,pl.x,pl.y,1,1,pl.flp)
		if pl.dashing then
		 pal(8,blink_g)
		 pal(9,blink_g)
		 pal(2,bcol[blink_g_i])
		 pal(4,bcol[blink_g_i])
		 spr(pl.sp,pl.x,pl.y,1,1,pl.flp)
		end
	 spr(pl.sp,pl.x,pl.y,1,1,pl.flp)
	else
	 if sin(t/5)<0.1 then
	  for i=1,15,1 do
		  pal(i,0)
		 end
		 
		 outline(pl.sp,pl.x,pl.y,1,1,pl.flp)
		 if pl.dashing then
			 pal(8,blink_g)
		  pal(9,blink_g)
		  pal(2,bcol[blink_g_i])
		  pal(4,bcol[blink_g_i])
			 spr(pl.sp,pl.x,pl.y,1,1,pl.flp)
			end
		 spr(pl.sp,pl.x,pl.y,1,1,pl.flp)
	 end
	end
 
	for k in all(kicks) do
  pal(8,blink_g)
  pal(2,bcol[blink_g_i])
  
	 if k.type==2 then
	  sspr((k.sp%16)*8,flr(k.sp/16)*8,16,16,k.x,k.y,k.w,k.h,k.flp)
  else
	  sspr((k.sp%16)*8,flr(k.sp/16)*8,8,8,k.x,k.y,k.w,k.h,k.flp)
	 end
	 
	 pal()
	end
 pal()
 
 for p in all(ptcls) do
  circfill(p.x,p.y,p.r,p.color)
 end
 
 pal(14,0)
 for d in all(doors) do
  if d.place=="front" then
   sspr((d.sp%16)*8,flr(d.sp/16)*8,8,8,d.x,d.y,d.w,d.h)
  end
 end
 pal()
 
 if not pl.alive then
  rectfill(camx+19,camy+55,camx+107,camy+90,1)
  sprint("defeated!",camx+48,camy+60,8)
  sprint("press 🅾️ to continue",camx+24,camy+70,9)
  sprint("from checkpoint",camx+34,camy+80,9)
 end
 
 draw_hud()
 draw_upg()
 dgend()
end

function sprint(tx,x,y,col1,col2)
 for i=1.2,-0.9,-0.25 do
  print(tx,x+0.5+sin(i),y+0.5+ceil(i)-cos(i),i>0 and 0 or col2)
 end
 
 print(tx,x,y,col1)
end

function dgend()
 if pl.gend then
  blinkspeed=2.5
  sprint("congratulations!",camx+33,camy+30,blink_g+3,0)
  sprint("you got mythical orb!",camx+22,camy+50,11,0)
  sprint("cleared at :      sec.",camx+21,camy+70,11,0)
  sprint(flr(ct),camx+74,camy+70,11,0)
  sprint("thanks for playing!",camx+27,camy+90,8,0)
 end
end

function draw_hud()
 rectfill(camx,camy+118,camx+128,camy+128,0)
 for i=1,5 do
  spr(255,camx-5+8*i,camy+121)
 end
 
 for i=1,pl.hp do
  spr(254,camx-5+8*i,camy+121)
 end
 
 print("lv.",camx+52,camy+121,7)
 print(pl.upg,camx+64,camy+121,7)
 
 for j=1,6 do
  spr(214,camx+68+8*j,camy+120)

  if key[j]>0 then
   spr(207+j,camx+68+8*j,camy+120)
  end
 end
end

function draw_upg()
 if upgt then
  blinkspeed=4
  rectfill(camx+8,camy+8,camx+120,camy+106,blink_g)
  rectfill(camx+10,camy+10,camx+118,camy+104,3)
  sprint("level up!     ->     ",camx+27,camy+18,10)
  sprint(pl.upg-1,camx+74,camy+18,10)
  sprint(pl.upg,camx+96,camy+18,10)
  
  sprint("you learned             !",camx+16,camy+32,7)
  if pl.upg==1 then
   sprint("kick attack",camx+65,camy+32,11)
   sprint("let's beat them up!",camx+28,camy+46,7)
   spr(22,camx+40,camy+68)
   spr(36,camx+60,camy+68)
   spr(43,camx+80,camy+68)
   for i=0,2 do
    sprint("❎",camx+40+20*i,camy+90,12)
   end
  elseif pl.upg==2 then
   sprint("double jump",camx+65,camy+32,11)
   sprint("now you can get higher!",camx+19,camy+46,7)
   spr(13,camx+60,camy+62)
   spr(199,camx+60,camy+75)
   sprint("🅾️ in the air",camx+37,camy+90,12)
  elseif pl.upg==3 then
   sprint("sommersault",camx+65,camy+32,11)
   sprint("break the hard rocks   !",camx+17,camy+46,7)
   pal(14,0)
   spr(83,camx+99,camy+45)
   pal()
   spr(55,camx+56,camy+70)
   sspr(48,32,8,8,camx+59,camy+58,16,24)
   sprint("⬆️ + ❎",camx+51,camy+90,12)
  elseif pl.upg==4 then
   sprint("meteor drop",camx+65,camy+32,11)
   sprint("it's time to dig down   !",camx+16,camy+46,7)
   pal(14,0)
   spr(83,camx+102,camy+45)
   pal()
   spr(20,camx+60,camy+60)
   sspr(48,40,8,8,camx+57,camy+63,14,20)
   sprint("⬇️ + ❎",camx+51,camy+90,12)
  elseif pl.upg==5 then
   sprint("sneak dash",camx+65,camy+32,11)
   sprint("invincible against spikes!",camx+14,camy+46,7)
   pal(14,0)
   spr(157,camx+56,camy+69)
   spr(158,camx+64,camy+69)
   pal()
   for h=1,15 do
		  pal(h,11)
		 end
		 spr(31,camx+40,camy+69)
	  spr(31,camx+80,camy+69)
	  pal()
	  sprint("⬇️ + 🅾️",camx+51,camy+90,12)
  end
 end
end

function outline(sp,x,y,w,h,flp)
 for i=1,15,1 do
	 pal(i,0)
	end
	
	for j=-1,1 do
		for k=-1,1 do
		 spr(sp,x-j,y-k,w,h,flp)
		end
	end
	pal()
end
-->8
--collision
function collide_map(obj,aim,flag)
 local x=obj.x local y=obj.y
 local w=obj.w local h=obj.h
 
 local x1=0 local y1=0
 local x2=0 local y2=0
 
 if aim=="left" then
   x1=x-1    y1=y
   x2=x      y2=y+h-1
 elseif aim=="right" then
   x1=x+w-1  y1=y
   x2=x+w    y2=y+h-1
 elseif aim=="up" then
   x1=x+2    y1=y-1
   x2=x+w-3  y2=y
 elseif aim=="down" then
   x1=x+2    y1=y+h
   x2=x+w-3  y2=y+h
 end
 
 x1/=8 y1/=8
 x2/=8 y2/=8
 
 if fget(mget(x1,y1),flag)
 or fget(mget(x1,y2),flag)
 or fget(mget(x2,y1),flag)
 or fget(mget(x2,y2),flag) then
  return true
 else
  return false
 end
end


function objcol(a,b)
 local xcol=true
 local ycol=true
 
 if a.x>b.x+b.w-1
 or a.x+a.w-1<b.x then
  xcol=false
 end
 
 if a.y>b.y+b.h-1
 or a.y+a.h-1<b.y then
  ycol=false
 end
 
 if xcol and ycol then
  return true
 else
  return false
 end
end
-->8
--player
function pl_update()
 pl.dy+=pl.gravity
 pl.dx*=friction
 
 if pl.y<127 then ststage=1 else ststage=2 end
 
 if pl.atcool then
  pl.atcool-=1
  if pl.atcool<=0 then
   pl.atcool=0
  end
 end
 
 if pl.upg>4 then
	 if btn(⬇️) and btnp(🅾️)
	 and pl.dashcool==0
	 and pl.dashcount==0
	 and not pl.kick
	 and pl.landed then
	  pl.dashing=true
	  pl.dashcool=20
	  pl.dashcount=14
	  sfx(10)
	 end
	end
 
 if pl.upg>2 then
	 if btn(⬆️) and btnp(❎)
	 and pl.atcool<=0 then
	  pl.kick=true
			pl.frame=1
			pl.attime=12
			pl.atcool=18
			pl.kicktype=7
			pl.dx=0.6*pl.dir
			pl.dy=-3.5
			sfx(7)
	 end
	end
 
 if pl.upg>3 then
	 if btn(⬇️) and btnp(❎)
	 and pl.atcool<=0 then
	  pl.kick=true
			pl.frame=1
			pl.attime=300
			pl.atcool=301
			pl.kicktype=3
			pl.dy=-3
			pl.dx=0
			sfx(7)
	 end
	end
 
 if pl.dashcool>0 then
  pl.dashcool-=1
 end
 
 if pl.dashcount>0 then
  pl.dashcount-=1
  if pl.dashcount<=0 then
   pl.dashing=false
   pl.max_dx=1.6
  end
 end
 
 if not pl.dmgd then
  if pl.upg>0 then
	  if btnp(❎) then
			 if pl.atcool<=0 then
			  pl.kick=true
			  pl.dashing=false
			  pl.frame=1
			  sfx(7)
			  if not pl.landed then
					  pl.attime=16
					  pl.atcool=17
					  pl.kicktype=2
				 else
				  if pl.stance==1 then
					  pl.attime=13
					  pl.atcool=15
					  pl.kicktype=1
					  pl.dx=0.2*pl.dir
					 elseif pl.stance==2 then
					  pl.attime=20
					  pl.atcool=21
					  pl.kicktype=5
					  pl.dx=0.3*pl.dir
					 elseif pl.stance==3 then
					  pl.attime=19
					  pl.atcool=19
					  pl.kicktype=6
					  pl.dx=0.6*pl.dir
					 end
				 end
			 end
			end
		end
	end
	
  if pl.attime>0 then
	  pl.attime-=1
	   if pl.kicktype==1 then
	    if pl.attime==10 then
	     pl.stance=2
			   if pl.flp then
			    kick_spawn(1,pl.x-8,pl.y-3,1)
			   else
			    kick_spawn(1,pl.x+2,pl.y-3,0)
			   end
			  elseif pl.attime==8 then
			   pl.atcool=0
			  end
			 elseif pl.kicktype==3 then
			  pl.dx=0
			  pl.max_dy=6
			  if pl.attime==290 then
			   pl.dy=6
			   kick_spawn(3,pl.x-3,pl.y+6,1)
			  elseif pl.attime<=290 then
			   for i=(pl.x-3)/8,(pl.x+pl.w+4.5)/8 do
			    for j=(pl.y+6)/8,(pl.y+14)/8 do
			     v=mget(i,j)
			     if fget(v,3) then
			      mset(i,j,0)
			      hstop=4
			      camera_shake(2,2)
						   for k=0,3 do
 						   add_ptcl(3,i*8,j*8)
	 					   add_ptcl(4,i*8,j*8)
	 					  end
						   sfx(5)
			     end
			    end
			   end
			  end
 		 elseif pl.kicktype==5 then
	    if pl.attime==13 then
	     pl.stance=3
			   if pl.flp then
			    kick_spawn(5,pl.x-12,pl.y-3,1)
			   else
			    kick_spawn(5,pl.x+2,pl.y-3,0)
			   end
			  elseif pl.attime==10 then
			   pl.atcool=0
			  end
 		 elseif pl.kicktype==6 then
	    if pl.attime==18 then
			   if pl.flp then
			    kick_spawn(6,pl.x-18,pl.y-3,1)
			   else
			    kick_spawn(6,pl.x+2,pl.y-3,0)
			   end
			   pl.stance=1
			  end
			 elseif pl.kicktype==7 then
			  if pl.attime==11 then
			   if pl.flp then
			    kick_spawn(7,pl.x-8,pl.y-8,1)
			   else
			    kick_spawn(7,pl.x,pl.y-8,0)
			   end
			  elseif pl.attime<=10 then
			   if pl.flp then
			    for i=(pl.x-8)/8,(pl.x+pl.w-1)/8 do
					   for j=(pl.y-4)/8,(pl.y+4)/8 do
					    v=mget(i,j)
					    if fget(v,3) then
					     mset(i,j,0)
					     hstop=4
					     camera_shake(2,2)
							   for k=0,3 do
		 					   add_ptcl(3,i*8,j*8)
			 				   add_ptcl(4,i*8,j*8)
			 				  end
							   sfx(5)
					    end
					   end
					  end
			   else
				   for i=(pl.x)/8,(pl.x+16)/8 do
					   for j=(pl.y-4)/8,(pl.y+4)/8 do
					    v=mget(i,j)
					    if fget(v,3) then
					     mset(i,j,0)
					     hstop=4
					     camera_shake(2,2)
							   for k=0,3 do
		 					   add_ptcl(3,i*8,j*8)
			 				   add_ptcl(4,i*8,j*8)
			 				  end
							   sfx(5)
					    end
					   end
				   end
				  end
				 end
		  elseif pl.kicktype==2 then
		   if btn(⬅️) then
		    pl.dx-=1.6
		   elseif btn(➡️) then
		    pl.dx+=1.6
		   end
		   
		   if pl.attime==15 then
			   if pl.flp then
			    kick_spawn(2,pl.x-10,pl.y-8,1)
			   else
			    kick_spawn(2,pl.x-10,pl.y-8,0)
			   end
			  elseif pl.attime==8 then
			   sfx(7)
			  end
		  end
	  if pl.attime<=0 then
	   pl.kick=false
	   pl.frame=1
	   pl.attime=0
	   pl.stance=1
	  end
	 elseif pl.dashing then
	  pl.max_dx=3
	  pl.dx=3*pl.dir
	  pl.dy=0
	  if pl.flp then
	   for i=0,4 do
	    add_ptcl(2,pl.x+7,pl.y+7)
	   end
	  else
	   for i=0,4 do
		   add_ptcl(2,pl.x,pl.y+7)
		  end
		 end
	 else
	   pl.max_dx=1.6
	   pl.max_dy=4.8
	   if btn(⬅️) then
	     pl.dx-=1.6
	     pl.dir=-1
	     pl.running=true
	   end
	   
	   if btn(➡️) then
	     pl.dx+=1.6
	     pl.dir=1
	     pl.running=true
	   end
	   
	   if not pl.kick then
		   if pl.dir<0 then
		     pl.flp=true
		   elseif pl.dir>0 then
		     pl.flp=false
		   end
		  end
	   
	   if amove_can and btnp(⬆️) then
	    atime=0
	    hstop=100
	   end
	   
	   if btnp(🅾️) then
	    if pl.landed then
	     pl.dy-=pl.boost
	     pl.landed=false
	     sfx(00)
	    end
	    
	    if pl.upg>1 then
		    if pl.jumping
		    and pl.jumpcount<1 then
		     pl.dy=-3.5
		     pl.jumpcount+=1
		     circ_spawn(1,pl.x,pl.y+8)
		     sfx(1)
		    elseif pl.falling
		    and pl.jumpcount<1 then
		     pl.dy=-3.5
		     pl.jumpcount+=1
		     circ_spawn(1,pl.x,pl.y+8)
		     sfx(1)
		    end
		   end
	   end
  end
  
  if pl.running
  and not btn(⬅️)
  and not btn(➡️)
  and not pl.falling
  and not pl.jumping then
    pl.dx=0
    pl.running=false
  end
  
  if collide_map(pl,"down",2) then
	  amove_can=true
	 else
	  amove_can=false
		end
  
  if pl.dy>0 then
    pl.falling=true
    pl.landed=false
    pl.jumping=false
    
    pl.dy=limit_speed(pl.dy,pl.max_dy)
    
    if collide_map(pl,"down",0) then
      pl.landed=true
      pl.falling=false
      if pl.kicktype==2
      or pl.kicktype==3
      or pl.kicktype==4 then
       pl.kick=false
       pl.attime=0
       pl.atcool=0
       for k in all(kicks) do
        del(kicks,k)
       end
      end
      pl.dashcount=0
      pl.jumpcount=0
      pl.cooldown=0
      pl.dy=0
      pl.y-=((pl.y+pl.h+1)%8)-1
    end
  elseif pl.dy<0 then
    pl.jumping=true
    if collide_map(pl,"up",1) then
      pl.dy=0
    end
  end
  
  if pl.dx<0 then
    pl.dx=limit_speed(pl.dx,pl.max_dx)
    if collide_map(pl,"left",1) then
      pl.dx=0
    end
    
    if collide_map(pl,"left",4)
    and not pl.dashing then
      pl.dx=0
    end
  elseif pl.dx>0 then
    pl.dx=limit_speed(pl.dx,pl.max_dx)
    if collide_map(pl,"right",1) then
      pl.dx=0
    end
    
    if collide_map(pl,"right",4)
    and not pl.dashing then
      pl.dx=0
    end
  end
  
	 if collide_map(pl,"left",5)
	 or collide_map(pl,"right",5) then
		  local mxl = (pl.x-3)/8
		  local mxr = (pl.x+10)/8
		  local my = (pl.y+4)/8
		  local vl = mget(mxl,my)
		  local vr = mget(mxr,my)
		  
		  if pl.landed then
			  if pl.flp and vl==105 and key[1]>0
			  or not pl.flp and vr==105 and key[1]>0 then
			   ckey[1]=true
				  if key[1]>0
				  and btnp(❎) then
				   key[1]-=1
				   if pl.flp then
			 	   mset(mxl,my,0)
			 	  else
			 	   mset(mxr,my,0)
			 	  end
			 	  sfx(11)
			 	  ckey[1]=false
			 	 end
		 	 else
		 	  ckey[1]=false
		 	 end
		 	 
		 	 if pl.flp and vl==106 and key[2]>0
			  or not pl.flp and vr==106 and key[2]>0 then
			   ckey[2]=true
			   if key[2]>0
			   and btnp(❎) then
			    key[2]-=1
			    if pl.flp then
		 	    mset(mxl,my,0)
		 	   else
		 	    mset(mxr,my,0)
		 	   end
		 	   sfx(11)
		 	   ckey[2]=false
		 	  end
		 	 else
		 	  ckey[2]=false
		 	 end
		 	 
		 	 if pl.flp and vl==107 and key[3]>0
			  or not pl.flp and vr==107 and key[3]>0 then
			   ckey[3]=true
			   if key[3]>0
			   and btnp(❎) then
			    key[3]-=1
			    if pl.flp then
		 	    mset(mxl,my,0)
		 	   else
		 	    mset(mxr,my,0)
		 	   end
		 	   sfx(11)
		 	   ckey[3]=false
		 	  end
		 	 else
		 	  ckey[3]=false
		 	 end
		 	 
		 	 if pl.flp and vl==108 and key[4]>0
			  or not pl.flp and vr==108 and key[4]>0 then
			   ckey[4]=true
			   if key[4]>0
			   and btnp(❎) then
			    key[4]-=1
			    if pl.flp then
		 	    mset(mxl,my,0)
		 	   else
		 	    mset(mxr,my,0)
		 	   end
		 	   sfx(11)
		 	   ckey[4]=false
		 	  end
		 	 else
		 	  ckey[4]=false
		 	 end
		 	 
		 	 if pl.flp and vl==109 and key[5]>0
			  or not pl.flp and vr==109 and key[5]>0 then
			   ckey[5]=true
			   if key[5]>0
			   and btnp(❎) then
			    key[5]-=1
			    if pl.flp then
		 	    mset(mxl,my,0)
		 	   else
		 	    mset(mxr,my,0)
		 	   end
		 	   sfx(11)
		 	   ckey[5]=false
		 	  end
		 	 else
		 	  ckey[5]=false
		 	 end
		 	 
		 	 if pl.flp and vl==110 and key[6]>0
			  or not pl.flp and vr==110 and key[6]>0 then
			   ckey[6]=true
			   if key[6]>0
			   and btnp(❎) then
			    key[6]-=1
			    if pl.flp then
		 	    mset(mxl,my,0)
		 	   else
		 	    mset(mxr,my,0)
		 	   end
		 	   sfx(11)
		 	   ckey[6]=false
		 	  end
		 	 else
		 	  ckey[6]=false
		 	 end
	   end
  end
  
  pl.x+=pl.dx
  pl.y+=pl.dy
  
  if pl.invul==0
  and not pl.kick
  and not pl.dashing then
	  for e in all(enemies) do
	   if objcol(pl,e) then
		    pl.dmgd=true
		    pl.dmgtime=10
		    pl.invul=30
		    if e.type==7 or e.type==8 then
	 			  pl.hp-=2
	 			 else
	 			  pl.hp-=1
	 			 end
		    sfx(2)
		    if pl.x<e.x then
		     pl.dx=-1.5
		    elseif pl.x>e.x then
		     pl.dx=1.5
		    end
		    
		    if pl.y<e.y then
		     pl.dy=-1.5
		    elseif pl.y>e.y then
		     pl.dy=1.5
		    end
	   end
	  end
	  
	  if not pl.dashing then
		  if collide_map(pl,"left",4)
		  or collide_map(pl,"right",4)
		  or collide_map(pl,"up",4)
	   or collide_map(pl,"down",4) then
		   pl.dmgd=true
			  pl.dmgtime=10
			  pl.invul=30
 			 pl.hp-=1
			  sfx(2)
		  end
		 end
	 else
	  pl.invul-=1
	  if pl.invul<=0 then
	   pl.invul=0
	  end
	 end
  
  if pl.dmgtime>0 then
   pl.dmgtime-=1
   if pl.dmgtime<=0 then
    pl.dmgd=false
   end
  end

  if collide_map(pl,"down",7) then
   boss=true
   cboss=true
  end
  
  if pl.x<map_start then
     pl.x=map_start
  end
  
  if pl.x>map_end-pl.w then
     pl.x=map_end-pl.w
  end
  
  if pl.y<map_top then
     pl.y=map_top
  end
  
  if pl.y>map_bottom-pl.h then
     pl.y=map_bottom-pl.h
  end
end

function pl_animate()
  if not pl.alive then
    pl.sp=18
  elseif pl.dmgd then
    pl.sp=15
  elseif pl.kick then
   if pl.kicktype==1 then
    pl.ani={16,21,22,22,22,22}
    pl.frame+=0.5
   elseif pl.kicktype==5 then
    pl.ani={33,34,35,36,37,38,39,40}
    pl.frame+=0.5
   elseif pl.kicktype==6 then
    pl.ani={40,41,42,43}
    pl.frame+=0.5
   elseif pl.kicktype==7 then
    pl.ani={16,54,55,56,57,58}
    pl.frame+=0.5
   elseif pl.kicktype==2 then
    pl.ani={30,29,28,27,26,25,24,23}
    pl.frame+=1
   elseif pl.kicktype==3 then
    pl.ani={16,7,20}
    pl.frame+=0.5
   end
    if flr(pl.frame)>#pl.ani then
     if pl.kicktype==6 or pl.kicktype==3 then
      pl.frame=#pl.ani
     else
      pl.frame=1
     end
    end
    pl.sp=pl.ani[flr(pl.frame)]
  elseif pl.dashing then
    pl.sp=31
  elseif pl.jumping then
    pl.sp=13
  elseif pl.falling then
    pl.sp=14
  elseif pl.running then
    pl.ani={2,3,4,5,6,7,8,9,10,11,12}
    pl.frame+=0.5
    if flr(pl.frame)>#pl.ani then
      pl.frame=1
    end
    pl.sp=pl.ani[flr(pl.frame)]
  else pl.sp=1
  end
end

function limit_speed(num,maximum)
  return mid(-maximum,num,maximum)
end
-->8
--enemies
function enemy_spawn(entype,mx,my)
 local e={}
  e.type=entype
  e.x=mx
  e.y=my
  e.w=8
  e.h=8
  e.frame=1
  e.flp=false
  e.ani={}
 
	 if e.type==nil or e.type==0 or e.type==1 then
	    e.dx=0.5
	    e.dy=0
	    e.sp=192
	    e.ani={192,193}
	 elseif e.type==2 then
	    e.dx=0.7
	    e.dy=0
	    e.sp=192
	    e.ani={192,193}
	 elseif e.type==3 then
	    e.dx=1.5
	    e.dy=0
	    e.sp=194
	    e.ani={194,195}
	 elseif e.type==4 then
	    e.dx=0
	    e.dy=1.3
	    e.sp=194
	    e.ani={194,195}
	 elseif e.type==5 then
	    e.dx=0
	    e.dy=1
	    e.sp=224
	    e.ani={224,225,226,227}
	 elseif e.type==6 then
	    e.dx=1.5
	    e.dy=0
	    e.sp=224
	    e.ani={224,225,226,227}
	 elseif e.type==7 then
	    e.dx=rnd(1)+1.5
	    e.dy=0
	    e.sp=194
	    e.ani={194,195}
	 elseif e.type==8 then
	    e.dx=0
	    e.dy=rnd(1)+1.5
	    e.sp=194
	    e.ani={194,195}
	 end
	 
	 add(enemies,e)
end


function enemy_update()
 for e in all(enemies) do
  if e.type==7 or e.type==8 then
   add_ptcl(10,rnd(10)+e.x-2,e.y+4)
  end
   
  if e.type==1
  or e.type==2 then
    e.dy+=pl.gravity/3
  end
  
  e.x+=e.dx
  e.y+=e.dy
  if e.dx>=0.1 then
   e.flp=false
  elseif e.dx<=-0.1 then
   e.flp=true
  end
  
  if e.type==1
  or e.type==2
  or e.type==3
  or e.type==7 then
	  if collide_map(e,"down",0) then
	   e.dy=0
	   e.y-=((e.y+e.h+1)%8)-1
	  end
	  
	  if e.x<map_start then
     e.dx=-e.dx
   end
  
   if e.x>map_end-e.w then
     e.dx=-e.dx
   end
  elseif e.type==4
  or e.type==5
  or e.type==8 then
   if collide_map(e,"down",0)
   or collide_map(e,"up",1) then
	   e.dy=-e.dy
	  end
  end
  
	 if collide_map(e,"left",1)
	 or collide_map(e,"left",4)
	 or collide_map(e,"left",6)
	 or collide_map(e,"right",1)
	 or collide_map(e,"right",4)
	 or collide_map(e,"right",6) then
	  e.dx=-e.dx
	 end
  
  if e.y>map_bottom then
     del(enemies,e)
  end
  
	  e.frame+=0.3
	  if flr(e.frame)>#e.ani then
	    e.frame=1
	  end
	  
	  e.sp=e.ani[flr(e.frame)]
 end
end
-->8
--kick
function kick_spawn(attype,kx,ky,flpx)
 local k={}
  k.type=attype
  k.x=kx
  k.y=ky
  k.dx=0
  k.dy=0
  k.life=0
  k.atk=5
  k.frame=1
  k.flp=false
  k.ani={}
 
	 if k.type==nil or k.type==1 then
	    k.w=14
	    k.h=12
	    k.life=3
	    k.sp=68
	    k.ani={68,69,70,71}
	 elseif k.type==2 then
	    k.w=28
	    k.h=28
	    k.life=16
	    k.sp=72
	   	k.ani={72,74,76,78}
	 elseif k.type==3 then
	    k.w=14
	    k.h=20
	    k.life=290
	    k.sp=84
	   	k.ani={84,85,86}
	 elseif k.type==5 then
     k.w=18
	    k.h=12
	    k.life=6
	    k.sp=68
	    k.ani={68,68,69,69,70,70,71}
	 elseif k.type==6 then
     k.w=24
	    k.h=12
	    k.life=10
	    k.sp=68
	    k.ani={68,69,69,69,69,70,70,70,71,71}
	 elseif k.type==7 then
     k.w=16
	    k.h=24
	    k.life=10
	    k.sp=68
	    k.ani={68,68,69,69,70,70,71,71,87,87}
	 end
	 
	 if flpx==0 then
   k.flp=false
  elseif flpx==1 then
   k.flp=true
  end
	 
	 add(kicks,k)
end

function kick_update()
 for k in all(kicks) do
  for e in all(enemies) do
   if objcol(k,e) then
    if e.type==5 or e.type==6 then
     sfx(12)
    else
	    del(enemies,e)
	    for i=0,13 do
		    add_ptcl(1,e.x+4,e.y+4)
		   end
	    camera_shake(2,2)
		   hstop=4
	    sfx(5)
	    
	    if #enemies<1 and #items<=0 then
      item_spawn(1,188,144)
     end
	   end
   end
  end
  
  if k.type==2 then
   if pl.dx>1.3 then
    k.x=pl.x-12
   elseif pl.dx<-1.3 then
    k.x=pl.x-9
   else
    k.x=pl.x-10
   end
   
   if pl.dy>0 then
    k.y=pl.y-11
   elseif pl.dy<0 then
    k.y=pl.y-8
   end
  end
  
  k.x+=k.dx
  k.y+=k.dy
  k.dx=pl.dx
  k.dy=pl.dy
  k.life-=1
  if k.life<=0 then
   del(kicks,k)
  end
  
  k.frame+=1
  
  if flr(k.frame)>#k.ani then
   if k.type==4 or k.type==3 then
    k.frame=#k.ani
   else
    k.frame=1
   end
  end
  
  k.sp=k.ani[flr(k.frame)]
 end
end
-->8
--items
function item_spawn(id,ix,iy)
 local i={}
  i.type=id
  i.x=ix
  i.y=iy
  i.w=8
  i.h=8
  i.frame=1
  i.ani={}
 
	 if i.type==1 then
	  i.dy=0.5
	  i.sp=141
	  i.ani={141,142}
	 elseif i.type==2 then
	  i.sp=59
	  i.ani={59,60}
	 elseif i.type==3 then
	  i.sp=121
	  i.ani={121,122}
	 elseif i.type==4 then
	  i.sp=121
	  i.ani={121,122}
	  i.col1=8
	  i.col2=2
	 elseif i.type==5 then
	  i.sp=121
	  i.ani={121,122}
	  i.col1=13
	  i.col2=1
	 elseif i.type==6 then
	  i.sp=121
	  i.ani={121,122}
	  i.col1=12
	  i.col2=13
	 elseif i.type==7 then
	  i.sp=121
	  i.ani={121,122}
	  i.col1=11
	  i.col2=3
	 elseif i.type==8 then
	  i.sp=121
	  i.ani={121,122}
	  i.col1=9
	  i.col2=4
	 end
	 
	 add(items,i)
end

function item_update()
 for i in all(items) do
  if i.type==1 then
   add_ptcl(10,rnd(10)+i.x-2,i.y+4)
   i.y+=i.dy
   if collide_map(i,"down",0) then
    i.dy=0
    i.y-=2
   end
  elseif i.type==2 then
   add_ptcl(9,rnd(10)+i.x-2,i.y+4)
  end
 
  if objcol(pl,i) then
   if i.type==1 then
	   pl.gend=true
	   del(items,i)
	   hstop=1
	   sfx(13)
	   sfx(14)
	  elseif i.type==2 then
	   pl.upg+=1
	   del(items,i)
	   upgt=true
	   sfx(4)
	  elseif i.type==3 or i.type==4 or i.type==5 or i.type==6 or i.type==7 or i.type==8 then
	   key[i.type-2]+=1
	   del(items,i)
	   hstop=4
	   sfx(3)
	  end
  end
  
  i.frame+=0.075
  
  if flr(i.frame)>#i.ani then
   i.frame=1
  end
  
  i.sp=i.ani[flr(i.frame)]
 end
end
__gfx__
00000000000000000499999004999990049999900000000000000000000000000499999004999990049999900000000000000000049999900499999000000000
0000000004999990047b9b70047b9b70047b9b70049999900499999004999990047b9b70047b9b70047b9b700499999004999990047b9b70047b9b7049999900
00700700047b9b70049999900499999004999990047b9b70047b9b70047b9b70049999900499999004999990047b9b70047b9b70049999900499999049997b00
00077000049999900499999004999990049999900499999004999990049999900499999004999990049999900499999004999990049999900499999049999900
00077000049999900228999004228990049228900499999004999990049999900499999004999990049999900499999004999990022899900499999049999900
00700700228999980228228000228800002228000499228024999228049922800022280000228800022822800228999022899998022828000022828049999928
00000000228002280228228000228800002228000228228022800228022822800022280000228800022822800228228022800228022828000022828000228228
00000000228002280000228000022800002280000228228022800228022822800002280000228000022800000228228022800228000228000022800000228000
00000000000000000000000000000000049999900000000000000000049999900999900000000000000098800822822000000000000000000000044000499999
00000000000000000000000000000000049999904999990049999900047b9b70447bb9009799988800999820082282208208200022244444000044490049997b
049999900499999067666ddd49999900047b9b7047b9b70047b9b72804999990449999909b999222099992000822822088288200222999790024497900499999
047b9b70047b9b706766655547b9b7000499999049999900499999280499999004499990999992229b9998800999994099994400888999b9028499b902289999
0499999004999990666665554999990004999990499928804999990004999990004499999b9998889b994820099999400999944022299999088999b902289999
049999900499928067666ddd49999228002228004999288049999900022822800028828897999222979442000999994009999944222999b90029999002282800
249922800499928067666555499992280022280000228000002280000228228000028028444442229444000007b9b740009bb744888999790289990000022800
22802280000228001111155500022280000228000022800000228000022822800000000000000000044000000999994000099990000000000889000000000000
ee0000ee0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000eeeeeeee00eeeeee00000ee000000eee
e000000e0000000004999990004999994999990049999900499999000499999004999990049999904999990049999900edddddde0eddddde0000ed6e00000ede
0000000004999990047b9b70004997b94997b90049997b004999990004999990079999900b7999904b799900497b9900e666666ee666666e000ed6de00000e6e
00000000047b9b7004999990004999994999990049999900499999000499999004999990049999904999990049999900eddddddeedddddde00ed6dde00000ede
000000000499999004999990004228994999222849999900499999000499999004999990049999904992880049999228eadddddeeaddddde0ed6dd6e00000ede
000000000499999028899990004228994999222849999920499288002499928802289998042889904992880049999228eddddddeeddddddeed6dd6e000000ede
e000000e2499228028802280000022800022800000228220220288002220028802280228002882800228000002280000e666666ee66666e00ead6e0000000e6e
ee0000ee2280228000002280000022800022800000228000000288002220028802280228000022800228000002280000eddddddeedddde0000eee00000000ede
000000000000000000000000000000000000000000000000000000000000000002882880000000000000000000000000000000000ee6777ee7776ee06777e776
049999900049999900499999499999004999990049999900049999900499999002882880049999900499999000b0b0b0000b0b00e66777766777766e77776777
049999900049b7990047b9b747b9b7004997b9004997b900047b9b700499999004999990049999900499999000bb0bb00b0bbb000ee6666666666ee066666666
04999990004999990049999949999900499999004999990004999990042882880499999004999990049999900bba7ab00bbabab0000eeee66eeee000eeee6eee
04999990024999992888999942289900499922284999990004999990042882880499999004999990049999900ba77ab00ba7aab00ee777eeee777ee0777ee777
04999998024999992888999942289900499922284999922804999990049999900499999000000000000088800baaabb00ba77ab0e66767666676766e76766767
028002280000022800000228002280000022800000228228002882880000000000000000000000000000000000bbbb000bbaabb00ee666eeee666ee0666ee666
02800000000002280000022800228000002280000022800000288288000000000000000000000000000000000000000000bbbb00000eeee00eeee000eeee0eee
eeeeeeeeeeeeeeeeeeeeeeee11111111000000000000000000000000002888800000002288880000000000000000000000000888800000000000888888800000
e6666666666666666666666e1111111100000000000000000007bbb0000028880000000222288000000000000000000000008888280000000008888888880000
e6555555555555555555551e11111111000000000000000000007bbb000002880000000002228800000000000000000000088882228000000088882228888000
e1111111111111111111111e111111110000000000000000000007bb000000280000000000228880000000000000000000888822022800000888222222888800
eeeeeeeeeeeeeeeeeeeeeeee1111111100000000000000000000007b000000000000000000022888000822000000000008888220002200008822220002288880
0000000000000000000000001111111100000000000002280000007b000000000000000000022888008220000000000088882200000200008222000000228888
00000000000000000000000011111111003bb00000002888000007bb000000000000000000002288082200000000000288822000000000008220000000022888
00000000000000000000000011111111000000000000000000007bb0000000000000000000002288822000000000002288220000000000008200000000002288
00eeeeeeeeeeeeeeeeeeee00eeeeeeee000000000000000000000000288880000000000000002288882200000000002888220000000000002200000000000228
0ebbbbbbbbbbbbbbbbbbbbe0e5d66d5e000000000000000000000000028888000000000000022888888220000000022888220000000000002000000000002280
ebb3bb333bbb3bbb3bb3bbbeee5dd5ee000000000000000000000000002288000000200000228888888822000000222888822000000000000000000000022800
eb3333323b3333b33333b3bee5eeee5e002002000200002070000007000000000000220002288880088882200022228888822000000000000000000000228000
e3322222333223332223333ee66e65de0082280008200280b700007b000000000000822022888800008888222222888008882200000000000000000000000000
e2224644222222224422222ee6ded6de0008800008822880bb7007bb000000000000082228888000000888822288880000882220000000000000000000000000
e4944444444446444464444ee55e5d5e00000000000880000bb77bb0000000000000008288880000000088888888800000088222200000000000000000000000
e4444444449444444444449eeeeeeeee000000000000000000bbbb00000000000000000888800000000008888888000000008888220000000000000000000000
e4444444444444444444444eeeeeeeeeeeeeeeeeeeeeeeeeddddeeeeeeeeeeeeeeeeddddeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee0eeeeee0
e4444444444444444444444ee6666666666666666666661edddde11111111111111eddddeaaaaaaee888888eeddddddeecccccceebbbbbbee999999eeebbbbee
e9444444494444444944444ee6dddddddddddddddddddd1edddde11111111111111eddddea6666aee866668eed6666deec6666ceeb6666bee966669eebbb3bbe
e4444444444444444444444ee6dddddddddddddddddddd1edddde11111111111111eddddea6aa6aee868868eed6dd6deec6cc6ceeb6bb6bee969969eeb3333be
e4444444444444444444444ee6dddddddddddddddddddd1edddde11111111111111eddddea6666aee866668eed6666deec6666ceeb6666bee966669ee332233e
e4444644444446444444464ee6dddddddddddddddddddd1edddde11111111111111eddddea6666aee866668eed6666deec6666ceeb6666bee966669ee222222e
e4444444444444444444444ee6dddddddddddddddddddd1edddde11111111111111eddddeaaaaaaee888888eeddddddeecccccceebbbbbbee999999ee444464e
e4444444444444444444444ee6dddddddddddddddddddd1edddde11111111111111eddddeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee494444e
e4444444444444444449444ee6dddddddddddddddddddd1edddde111eeeeeeee111edddd000000000000000000eeeeeeeeeeeeeeeeeeee00e444444ee444444e
e6444444444444444444444ee6dddddddddddddddddddd1edddde111bbbbbbbb111edddd00aaa900000000000ebbbbbbbbbbbbbbbbbbbbe0e444644ee446444e
e4444944444449444444444ee6dddddddddddddddddddd1edddde1113bbb3bbb111edddd00a9a90000aaa900eb333333bb3333b3333333bee444444ee444444e
e4444444444444444444444ee6dddddddddddddddddddd1edddde1113b3333b3111edddd00aaa90000a9a900e3322222333223332222233ee444444ee444944e
e2444444446444444464442ee6dddddddddddddddddddd1edddde11133322333111edddd000a900000aaa900e2224494222462224449222ee444444ee244442e
e2244444444444444444422ee6dddddddddddddddddddd1edddde11122222222111edddd000aa900000a9000e4446444449444444644444ee494444ee224422e
0e22222222222222222222e0e6dddddddddddddddddddd1edddde11144444644111edddd000a9000000aa900e2222222222222222222222ee444464e0e2222e0
00eeeeeeeeeeeeeeeeeeee00e6dddddddddddddddddddd1edddde11144944444111edddd00000000000a9000eeeeeeeeeeeeeeeeeeeeeeeee444444e00eeee00
008888888888888888888888888888888888888888888888888888888888888888888888888888888888888220000000000000000000000000000000eeeeeeee
088888888888888888888888888888888888888888888888888888888888888888888888888888888888888822000000000000000090909000090900e516615e
888eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee882200000000000000099099009099900ee5115ee
88eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee8220000000000000099a7a90099a9a90e5eeee5e
88eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee822000000000000009a77a9009a7aa90e66e651e
88eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee822000000000000009aaa99009a77a90e61e161e
88eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee822000000000000000999900099aa990e55e515e
88eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee7776eeeeeeeeeeeeeeee82200000000000000000000000999900eeeeeeee
88eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee7776eeeeeeeeeeeeeeee8220000000000000000eeee00eeee000eeeeee00
88eeee777776eeeeeeeeeeeeeeeeee7776eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee7776eeeeeeeeeeeeeeee82200000000000000ee777eeee777ee0444444e0
88eeee777776eeeeeeeeeeeeeeeeee7776eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee7776eeeeeeeeeeeeeeee8220000000000000e66767666676766e4446444e
88ee7777777776eeeeeeeeeeeeeeee7776eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee82200000000000000ee666eeee666ee04444444e
88ee7776ee7776eeeeeeeeeeeeeeee7776eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee8220000000000000000eeee66eeee0004944444e
88ee7776ee7776eeeeeeeeeeeeeeee7776eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee82200000000000000ee7777667777ee04446444e
88ee7776ee7776eeeeeeeeeeeeeeee7776eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee8220000000000000e66666666666666e2222222e
88ee7776ee7776ee7776ee7776ee7777777776ee7776ee7776eeee777776eeeeee777776eeee77777776eeee82200000000000000eeeeeeeeeeeeee0eeeeeeee
88ee7776ee7776ee7776ee7776ee7777777776ee7776ee7776eeee777776eeeeee777776eeee77777776eeee8220000000000000000000000000000000000000
88ee7776ee7776ee7776ee7776eeee7776eeeeee7776ee7776eeeeeeee7776eeeeee7776eeee7776ee7776ee8220000000000000000000000000000000000000
88ee7776ee7776ee7776ee7776eeee7776eeeeee7776ee7776eeeeeeee7776eeeeee7776eeee7776ee7776ee8220000000000000000000000000000000000000
88ee7776ee7776ee7776ee7776eeee7776eeeeee7776ee7776eeee77777776eeeeee7776eeee7776ee7776ee8220000000000000000000000000000000000000
88ee7776ee7776ee7776ee7776eeee7776eeeeee7776ee7776eeee76667776eeeeee7776eeee7776ee7776ee8220000000000000000000000000000000000000
88ee7776ee7776ee7776ee7776eeee7776eeeeee7776ee7776ee7776ee7776eeeeee7776eeee7776ee7776ee8220000000000000000000000000000000000000
88ee7776ee7776ee7776ee7776eeee7776eeeeee7776ee7776ee7776ee7776eeeeee7776eeee7776ee7776ee8220000000000000000000000000000000000000
88ee7776ee7776ee7776ee7776eeee7776eeeeee77777776eeee7776ee7776eeeeee7776eeee7776ee7776ee8220000000000000000000000000000000000000
88ee7777777776ee7776ee7776eeee7776eeeeee77777776eeee7776ee7776eeeeee7776eeee7776ee7776ee8220000000000000eee0eeee0000000000000000
88eeee777776eeee7777777776eeeeee777776eeee7776eeeeeeee77777776eeee77777776ee7776ee7776ee8220000000000000777ee7770000000000000000
88eeee777776eeeeee77777776eeeeee777776eeee7776eeeeeeee77777776eeee77777776ee7776ee7776ee8220000000000000767667670000000000000000
88eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee8220000000000000666ee6660000000000000000
88eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee8220000000000000eee6eeee0000000000000000
888eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee88220000000000000777677770000000000000000
08888888888888888888888888888888888888888888888888888888888888888888888888888888888888882200000000000000677677660000000000000000
00888888888888888888888888888888888888888888888888888888888888888888888888888888888888822000000000000000eeeeeeee0000000000000000
00000000000000001000000100000000000000000000000000000000007bb700000000000000000000eeeeeeeeeeeeeeeeeeee00000000000000000000000000
000000000000000021000012001111000000000000000000003bb3000bb00bb000000000000000000e44444444444444444444e0000000000000000000000000
0000000000000000121001210012810000000000003bb30003b00b307b0000b7000aa00000000000e4444449444444444944444e000000000000000000000000
0000b700000000000111111000188100000bb00000b00b000b0000b0b000000b00a9aa00000aa000e4464444444444444444644e000000000000600000600000
0003878000003b70001281000111111000000000003bb30003b00b307b0000b700aa9a0000aa9a00e4444444444644444444444e000000000000000000000000
0003bbb00003b87800188100121001210000000000000000003bb3000bb00bb0000aa00000a9aa00e4444644444444444444444e000040000000000000000000
0033bb300033bbb30011110021000012000000000000000000000000007bb70000000000000aa000e4944444444446444464444e000000000000000000000000
033bb300333bbb300000000010000001000000000000000000000000000000000000000000000000e4444444449444444444449e000000000000000000004400
00000000000000000000000000000000000000000000000000000000eeeeeeeeeeeeeeee0eeeeee0e4444444444444444444444e000000000000000000004400
00aaa9000088820000ddd10000cccd0000bbb3000099940000555000ebbbbbbe44444444ee4444eee4444444444444444444444e000000000066000000000000
00a9a9000082820000d1d10000cdcd0000b3b3000094940000555000ebbb3bbe44449444e444944ee9444444494444444944444e000000000066000000000000
00aaa9000088820000ddd10000cccd0000bbb3000099940000555000eb3333be44444444e444444ee4444444444444444444444e000000000000000000000000
000a900000082000000d1000000cd000000b30000009400000050000e332233e46444444e444444ee4444444444444444444444e000000000000000000000000
000aa90000088200000dd100000ccd00000bb3000009940000055000e222222e44444464e444444ee4444644444446444444464e000000000000000000000000
000a900000082000000d1000000cd000000b30000009400000050000e444464e22222222e444464ee4444444444444444444444e000000000000000060000000
00000000000000000000000000000000000000000000000000000000eeeeeeeeeeeeeeeee494444ee4444444444444444444444e000006000000000000000000
0000007700000000770000000000000077777777eeeeeee0eeeeeeee00000000eeeeeeeee444444ee4444444444444444449444e000000000000000000000000
07600677070006707760067007600070766666650eaaae00e444444e00000000e4444444e444644ee6444444444444444444444e000000000000400000000000
06eeee6000eeee6006eeee6006eeee007666666500eae000e4ffff4e00000000e4444449e444444ee4444944444449444444444e000000000000000000000000
00e8820000e8820000e8820000e8820076666665000e0000e4ffff4e00000000e4464444e444444ee4444444444444444444444e000000000000000000000400
00e8820000e8820000e8820000e882007666666500000000e444444e00000000e4444444e444444ee2444444446444444464442e000000000000440000000000
062222600622220006222260002222607666666500000000eee44eee00000000e4444644e494444ee2244444444444444444422e000000000000440000000000
77600670076000700760067707000670766666650000000000e44e0000000000e4944444e444464e0e22222222222222222222e0000006600000000000000000
77000000000000000000007700000000555555550000000000e44e0000000000e4444444e444444e00eeeeeeeeeeeeeeeeeeee00000006600000000000000000
1111111111111111111111111111111111111111111111111111111111111111eeeeeeeee444444e00eeeeeeeeeeeeeeeeeeee00eeeeeeee0880880006606600
18888881188888811888888118888881188888811888888118888881188888814444444ee446444e0e44444444444444444444e0e777777e8888878066666660
18e8882118ee882118eeee2118eeee2118eeee211888ee2118888e21188888219444444ee444444ee4444444444644444446444ee766665e8888888066666660
18ee882118eee82118eee82118eeee21188eee21188eee211888ee21188ee8214444644ee444944ee4644444444444944444444ee766665e2888882056666650
18eee82118eee82118ee8821188ee8211888ee21188eee21188eee2118eeee214444444ee244442ee4444494444444444944444ee766665e0288820005666500
18eeee2118ee882118e888211888882118888e211888ee2118eeee2118eeee214464444ee224422ee4446444449444444446444ee766665e0028200000565000
12222221122222211222222112222221122222211222222112222221122222214444494e0e2222e0e2222222222222222222222ee555555e0000000000000000
11111111111111111111111111111111111111111111111111111111111111114444444e00eeee00eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee0000000000000000
__label__
ccccccccccccccccccccccccccc6666666666666666666666666666666666ccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
ccccccccccccccccccccccccccc6666666666666666666666666666666666ccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
ccc0c0c000c000ccccc00cccccc0006666666666666666666666666666666ccccccccc000c000c000c000ccccccc0ccccc000c000ccccccc0ccccc000c000ccc
cc0707077707770ccc0aa0cccc0aaa0666666666666666666666666666666cccccccc07770777077707770ccccc070ccc077707770ccccc070ccc077707770cc
cc0707070007070ccc00a0cccc0a0a0666666666666666666666666666666cccccccc00070707000700070cccc0700ccc070700070cccc0700ccc000707070cc
cc0707077007700ccc00a0cccc0a0a0cccccccccccccccccccccccccccccccccccccc07770707077700770cccc070cccc070700070cccc070cccc077707770cc
cc0777070007070c0cc0a0cc0c0a0a0cccccccccccccccccccccccccccccccccccccc07000707070000070cccc070cccc07070c070cccc070cccc070000070cc
cc00700777070700700aaa00a00aaa0cccccccccccccccccccccccccccccccccccccc07770777077707770ccc0700cccc07770c070ccc0700cccc077700070cc
cc00000000000000000000000000000cccccccccccccccccccccccccccccccccccccc00000000000000000ccc000ccccc00000c000ccc000ccccc00000c000cc
ccc00c00000000c00c0000c00c0000ccccccccccccccccccccccccccccccccccccccc0000000000000000cccc00cccccc0000cc00cccc00cccccc0000cc00ccc
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
ccccccccccc8888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888222ccccccccccc
cccccccccc888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888222cccccccccc
ccccccccc88880000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000088822ccccccccc
ccccccccc88880000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000088822ccccccccc
ccccccccc88000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000008822ccccccccc
ccccccccc88000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000008822ccccccccc
66666666688000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000008822ccccccccc
66666666688000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000008822ccccccccc
66666666688000000000000000000000000000000000000000000000000000000000000000000000000000000007777600000000000000000008822ccccccccc
66666666688000000000000000000000000000000000000000000000000000000000000000000000000000000007777600000000000000000008822ccccccccc
66666666688000000000000000000000000000000000000000000000000000000000000000000000000000000007777600000000000000000008822ccccccccc
66666666688000007777776600000000000000000000077776000000000000000000000000000000000000000007777600000000000000000008822ccccccccc
66666666688000007777776600000000000000000000077776000000000000000000000000000000000000000007777600000000000000000008822ccccccccc
66666666688000777777777776000000000000000000077776000000000000000000000000000000000000000000000000000000000000000008822ccccccccc
66666666688000777660077776000000000000000000077776000000000000000000000000000000000000000000000000000000000000000008822ccccccccc
77777777788000777660077776000000000000000000077776000000000000000000000000000000000000000000000000000000000000000008822ccccccccc
77777777788000777660077776000000000000000000077776000000000000000000000000000000000000000000000000000000000000000008822ccccccccc
77777777788000777660077776000000000000000000077776000000000000000000000000000000000000000000000000000000000000000008822ccccccccc
77777777788000777660077776007777600077760007777777777760077776000777600000777777660000000777777600000777777776600008822ccccccccc
77777777788000777660077776007777600077760007777777777760077776000777600000777777660000000777777600000777777776600008822ccccccccc
ccccccccc88000777660077776007777600077760000077776000000077776000777600000000007777600000007777600000777660077776008822ccccccccc
ccccccccc88000777660077776007777600077760000077776000000077776000777600000000007777600000007777600000777660077776008822ccccccccc
ccccccccc88000777660077776007777600077760000077776000000077776000777600000000007777600000007777600000777660077776008822ccccccccc
ccccccccc88000777660077776007777600077760000077776000000077776000777600000777777777600000007777600000777660077776008822ccccccccc
ccccccccc88000777660077776007777600077760000077776000000077776000777600000766667777600000007777600000777660077776008822ccccccccc
ccccccccc88000777660077776007777600077760000077776000000077776000777600077766007777600000007777600000777660077776008822ccccccccc
ccccccccc88000777660077776007777600077760000077776000000077776000777600077766007777600000007777600000777660077776008822ccccccccc
ccccccccc88000777660077776007777600077760000077776000000077777777760000077766007777600000007777600000777660077776008822ccccccccc
ccccccccc88000777660077776007777600077760000077776000000077777777760000077766007777600000007777600000777660077776008822ccccccccc
ccccccccc88000777777777776007777600077760000077776000000077777777760000077766007777600000007777600000777660077776008822ccccccccc
ccccccccc88000007777776600007777777777760000000077777760000077766000000000777777777600000777777776000777660077776008822ccccccccc
ccccccccc88000007777776600000007777777760000000077777760000077766000000000777777777600000777777776000777660077776008822666cccccc
ccccccccc88000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000008822666cccccc
ccccccccc88000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000008822666cccccc
ccccccccc88880000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000088822666cccccc
ccccccccc88880000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000088822666cccccc
66666666668888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888882226666cccccc
66666666666888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888822266666777777
66666666666ccccc7777777777777777777777777777777777777777777cccccccccccccccccccccccccc6666666666666666666666666666666666666777777
66666666666ccccc7777777777777777777777777777777777777777777cccccccccccccccccccccccccc6666666666666666666666666666666666666777777
66666666666ccccc7777777777777777777777777777777777777777777cccccccccccccccccccccccccc6666666666666666666666666666666666666777777
66666666666ccccc7777777777777777777777777777777777777777777ccccccccccccccccccccccccccccccc77777777777777777777777777777777777777
66666666666ccccc7777777777777777777777777777777777777777777ccccccccccccccccccccccccccccccc77777777777777777777777777777777777777
66666666666ccccc7777777777777777777777777777777777777777777ccccccccccccccccccccccccccccccc77777777777777777777777777777777777777
66666666666ccccc7777777777777777777777777777777777777777777ccccccccccccccccccccccccccccccc77777777777777777777777777777777777777
66666666666ccccc7777777777777777777777777777777777777777777ccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
66666666666ccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
6666666666666666666ccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
6666666666666666666cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc666666666666666666666666666666666
6666666666666666666cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc666666666666666666666666666666666
6666666666666666666cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc666666666666666666666666666666666
6666666666666666666cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc666666666666666666666666666666666
6666666666666666666ccccccccccccccccccccccccccccccccc666666666666666666666666666666666cccccccccc666666666666666666666666666666666
6666666666666666666ccccccccccc111c111c111cc11cc11ccc666111116666661116611666666116111c111c111c1116666666666666666666666666666666
6666666666666666666cccccccccc133313331333113311331cc6613333316666133311331666613313331333133313331666666666666666666666666666666
6666666666666666666cccccccccc131313131311131113110cc6133111331666013113131666131101311313131311310666666666666666666666666666666
6666666666666666666cccccccccc133313311331133313331cc6133131331666013113131666133311311333133101316666666666666666666666666666666
ccccccccccccccccccccccccccccc131113131311011311131cc6133111331666613113131666011311311313131311316666666666666666666666666666666
ccccccccccccccccccccccccccccc131013131333133113310cc6013333310666613113310666133101311313131311316666666666666666666666666666666
ccccccccccccccccccccccccccccc010c0101011101100110ccc6001111106666601001106666011060100101010100106666666666666666ccccccccccccccc
ccccccccccccccccccccccccccccc00cc00000000000c000cccc6600000066666600600066666000660060000000060066666666666666666ccccccccccccccc
cccccccccccccccccccccccccccccccccccccccccccccccccccc6666666666666666666666666666666666666666666666666666666666666ccccccccccccccc
cccccccccccccccccccccccccccccccccccccccccccccccccccc6666666666666666666666666666666666666666666666666666666666666ccccccccccccccc
ccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc666666666666666666666666666666666666ccccccccccccccc
ccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc666666666666666666666666666666666666ccccccccccccccc
ccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc666666666666666666666666666666666666ccccccccccc7777
ccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc66666667777777777777777777777777777777777777ccc7777
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc7777777777777777777777777777777777777ccc7777
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc7777777777777777777777777777777777777ccc7777
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc7777777777777777777777777777777777777ccc7777
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc7777777777777777777777777777777777777ccc7777
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc7777777777777777777777777777777777777ccc7777
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc7777777777777777777777777777777777777ccc7777
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc7777777777777777777777777777777777777ccc7777
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc7777777777777777777777777777777777777ccc7777
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc7777777777777777777777777777777777777ccccccc
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccc00000000cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccc04999990cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccc047b9b70cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccc04999990cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccc04999990cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccc04228990cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
cccccccccccccccccccccccccccccccccccccccccccccccccccccccccc00228800cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
ccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc022880ccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
ccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc002280ccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb
3bbb3bbb3bbb3bbb3bbb3bbb3bbb3bbb3bbb3bbb3bbb3bbb3bbb3bbb3bbb3bbb3bbb3bbb3bbb3bbb3bbb3bbb3bbb3bbb3bbb3bbb3bbb3bbb3bbb3bbb3bbb3bbb
33b33b3333b33b3333b33b3333b33b3333b33b3333b33b3333b33b3333b33b3333b33b3333b33b3333b33b3333b33b3333b33b3333b33b3333b33b3333b33b33
23333332233333322333333223333332233333322333333223333332233333322333333223333332233333322333333223333332233333322333333223333332
22222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222
46444444464444444644444446444444464444444644444446444400060004004600044446000404064444000604040406000404464004044640040406000444
44444494444444944444449444444494444444944444449444444077707770770077709440777070704440aaa0a0a0a0a0aaa0a0440aa0a0440aa0a0a0aaa094
44444444444444444444444444444444444444444444444444444077707070707070004440707070704440a0a0a0a0a0a0a0a0a040a0a0a040a0a0a0a0a0a044
44444444444444444444444444444444444444444444444444444070707770707077044440770077704440aa00a0a0a0a0aaa0a040a0a0a040a0a0a0a0aaa044
49444444494444444944444449444444494444444944444449444070707070707070044440707000704440a0a0a0a0aaa0a0a0a000a0a0a000a0a0aaa0a0a044
44444444444444444444444444444444444444444444444444444070707070777077704440777077704440a0a00aa00a00a0a0aaa0aa00aaa0aa00aaa0a0a044
44444464444444644444446444444464444444644444446444444000000000000000006440000000004440000000000000000000000000000000000000000064
44444444444444444444444444444444444444444444444444444000000000000000044440000000044440000400040040000000000040000000400000000444
22222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000

__gff__
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000111111010101000000000000000000000000000303030b0000000000000000000000000303030000000000002323232323230303030300000000070000000303030303
0000000000000000000000000000000300000000000000000000000000111183000000000000000000000000000000000000000000000000000000000011000000000000000000000000030303000000000000000000000307030303030000001111111100000040030303030300000000000000000000000303030303000000
__map__
507c7c7c7c7c7c7c7c51517c7c7c7c51517c7c7c7c7c7c7c7c7c7c7c7c7c7c7c7c7c7c7c7c7c7c7c7c7c7c7c7c7c7c51517c7c7c517c7c7c517c7c7c7c7c7c7c7c7c7c7c7c7c7c7c7c7c517c7c7c7c7c7c7c7c7c7c51517c7c7c7c7c7c7c7c51517c7c7c7c7c7c7c7c7c7c7c7c7c7c52cdcecfcdcecfcdcecfcdcecfcdcecfcd
7e000000003d3e0000707200000000606200000000000000000000000000000000000000000000000000000000000060620000007e0000007e00000000000000000000000000000000007e5353535353535353535360620000000000000000606200000000000000000000000000007edddedfdddedfdddedfdddedfdddedfdd
7e000000003d3e00006a6a00000000606200000000000000000000000000000000000000e700000000000000e7000060620000007e0000007e00000000000000000000000000000000007e5353535353535353535360620000000000000000606200000000000000000000000000007eedeeefedeeefedeeefedeeefedeeefed
7e5353507c7c7c7c7c517c7c7d53536062000000000000000000000000000050517c7c7c7c7c7c7c7c7c7c5200000060620000007f0000007e00000000000000000000000000000000007e535353535353535353536062000000000000000060620000e7000000000000000000e7007ecdcecfcdcecfcdcecfcdcecfcdcecfcd
7e53537e00000000007e000000000060617c7c7d00000000000000000000006062000053535353535353537e0000006062000000690000007e53537b7c7c7c7c7c7c7c7c7c7c7c5200007e5353537b515152535353707253535051515253537072535353507c7d40427b7c7c5253537edddedfdddedfdddedfdddedfdddedfdd
7e53537e00000000007e0000000000606200000000000000000000004041416062000053535353535353537e42000060617c7c7c517d53537e00000000000000000000000000007e00007e535353536061625353530000000060616162000000000000007e000000000000007e53537eedeeefedeeefedeeefedeeefedeeefed
7e53537e00000000007e0000000000606200000000000000000000000000006062404253535353000000007e00000060620000007e0000007e00000000000000000000000000007e00007e535353536061625353530000000060616162000000000000007e000000000000007e53537ecdcecfcdcecfcdcecfcdcecfcdcecfcd
7e53537e00007b7c7c7200000040426062000000000000006f0000000000006062535353535353000000007e00000060620000007e0000007e00000000000000000000000000007e0000607d5353537071717c7c7c7c7c517c716171717c7c51517c7c7c72000000000000007e53537edddedfdddedfdddedfdddedfdddedfdd
7e53537e0000000000000000000000606200000000000000707d00000000006062535353535353535353537e42000060620000007f0000006051515151517c7c7c7c7c7c7d53537e00007e5353535353535353535353537e00007e00000000606200000000000040420000007e53537eedeeefedeeefedeeefedeeefedeeefed
7e53537e0000000000000000000000606200000000000000000000000000006062535353535353535353537e0000006062000000690000006061616161720000000000000000007e00007e5353535353535353535353537e00007f00000000606200000000000000000000007e53537ecdcecfcdcecfcdcecfcdcecfcdcecfcd
7e53537e0000000000000000000000606200000000000000000000000000006062535353404141425353537e000000606253537b7c7c7c7c7171717172000000000000000000007e0000707c7c7c7c7c7c7c7d535353537e00006e0000000060617c7c7c52000000000000007e53537edddedfdddedfdddedfdddedfdddedfdd
7e5353607c7c7c5200000000004042707200000000000000000050515151516162535353535353535353537f42000070720000000000636464646500000000000000000000505162000000000000000000000000000000607c7c7d40420000707200000060520000000000007f53537eedeeefedeeefedeeefedeeefedeeefed
7e53537e0000007f00000000000000000000000000000000505161616161616162000000000053535353530000000000000000000000736667687500000000000000007b7c7171720000000000000000000000000000007e000000000000003d3e00000060615200000000000000007ecdcecfcdcecfcdcecfcdcecfcdcecfcd
7e53537e0000006d0000000000000000000000fd0000505161616161616161616200000000005353535353e70000000000000000000073764378750000fd00000000e70000000000e70000000000000000e700000000007e000000000000003d3e00fd0060616152000000000000007edddedfdddedfdddedfdddedfdddedfdd
7e535360515151515151515151515151515151515151616161616161616161616151515151515151515151515151515151515151515151517751515151515151515151515151515151515200004041505151515151515162420000505151515151515151616161615151515151515162edeeefedeeefedeeefedeeefedeeefed
7e535360616161616161616161616161616161616161616161616161616161616161616161616161616161616161616161616161616161616161616161616161616161616161616161616200000000606161616161616162000000606161616161616161616161616161616161616162cdcecfcdcecfcdcecfcdcecfcdcecfcd
e95353daebebebebebebebebebebebdbdbdbebebebebebebebebebebebebebdbdbebebebebebebebebebebebebebebdbdbebebebdbebebebebebebebebebebebebebdbebebebebebdbdbdc00000000dadbdbdbdbdbdbdbdc000000eaebebebebebebebebebebebebebebebebebebebdc00000000000000000000000000000000
e95353e90000000000000000000000eaebec00000000000000000000000000dadc0000000000000000000000000000dadc000000e900636464646500000000000000e90000000000daebec41420000dadbdbdbdbdbdbdbec4200000000000000000000000000000000000000000000e900000000000000000000000000000000
e95353e900000000000000000000000000fde7000000000000000000000000dadc0000000000000000000000000000dadc000000f900736667687500000000000000f90000000000e9000000000000dadbdbdbdbdbdbdc000000000000000000000000000000000000000000000000e900000000000000000000000000000000
e95353e90000000000000000404141cacb9f00000000000000000000000000dadc0000000000000000000000000000dadc0000006b007376437875000000000000006c0000000000e9000000000000dadbdbdbdbdbdbec000000000000000000000000000000000000000000000000e900000000000000000000000000000000
e95353e90000000000000000000000dadc0000000000000000000000000000dadc0000000000000000000000404141dadc0000cafbfbfbfbd8fbfbfbfbfbfbcbcbcbcbcbfc414200e90000000000cadbdbdbdbdbdbdc000000000000000000cacbfbfbfbfbfbfbfbfbfbfc41420000e900000000000000000000000000000000
e95353e90000000000000000000000dadc0000000000000000000000000000dadc0000000000004042000000000000dadc4200e93e0000000000000000003ddadbdbdbec00000000e900000000cadbdbdbdbdbdbdbec000000000000000000dadc00000000003d3f3e000000000000e900000000000000000000000000000000
e95353e9e70000e700000000000000dadc0000000000000000000000000000dadc0000000000000000000000000000dadc0000e93e0000000000000000003ddadbdbec0000000000e9000000cadbdbdbdbdbdbdbdc000000000000000000cadbdc00000000003d3f3e000000000000e900000000000000000000000000000000
e95353e90040420000000000000000dadc0000000000000000000000000000dadc4142000000000000000000000000dadc0000e93e0000000000000000003ddadbec000000004041f95353faebebebdbdbdbdbdbec000000000000000000dadbdc00000000003d3f3e000000000000e900000000000000000000000000000000
e95353e90000000000000000000000dadc0000000000404141420000000000dadc0000000000000000000000000000dadc0040e93e4200000000000000403ddadc0000000000000000000000000000dadbdbdbdc000000000000000000cadbdbdc00004041fafbfbfbfbfbfbfbfbfbdc00000000000000000000000000000000
e95353e9000000000000e70000e700dadc0000000000000000000000000000dadc0000000000004042000000000000dadc0000e93e0000009dbd9e0000003ddadc0000000000000000000000000000dadbdbdbec000000000000000000dadbdbdc00000000003d3f3e000000000000e900000000000000000000000000000000
e95353e90000000000000040420000dadc0000000000000000000000000000dadc0000000000000000000000000000dadc0000e93e0000003d3f3e0000003ddadc000000000000000000000000e700dadbdbdc000000000000000000cadbdbdbdc00000000003d3f3e000000000000e900000000000000000000000000000000
e95353e90000000000000000000000dadc0000000000000000000000000000dadc0000000000000000000040420000eaec4200e9000000403d3f3e42000000eaebfbfbfbfbfbfbfbfbfbfbfbfc5353eaebebec000000000000000000dadbdbdbdc00000000003d3f3e000000000000e900000000000000000000000000000000
e95353f90000000000000000000000dadc0000000000000000000000000000dadc000000000000000000000000000000000000e9000000003d3f3e0000000000000000000000000000000000000000000000000000000000000000cadbdbdbdbdbfbfbfbfbfbfbfbfbfbfc00000000e900000000000000000000000000000000
e95353fd00e7000000000000000000dadc0000000000000000000000000000dadc0000000000000000000000fd000000000000e9000000003d3f3e000000000000e7000000000000000000000000e7000000000000fd0000000000dadbdbdbdbdc0000000000000000000000000000e900000000000000000000000000000000
dacbcbcbcbcbcbcbcbcbcbcbcbcbcbdbdbcbcbcbcbcbcbcbcbcbcbcbcbcbcbdbdbcbcbcbcbcbcbcbcbcbcbcbcbcbcbcbcbcbcbdbcbcbcbcbcbcbcbcbcbcbcbcbcbcbcbcbcbcbcbcbcbcbcbcbcbcbcbcbcbcbcbcbcbcbcbcbcbcbcbdbdbdbdbdbdbcbcbcbcbcbcbcbcbcbcbcbcbcbcbdc51515151515151515151515151515151
eaebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebebec71717171717171717171717171717171
__sfx__
00010000000000000000000260502705028050290502a0502c0502c0502d0502f0503105031050000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0001000000000000000000027050280502a0502b0502c0502e0502f05031050330503405034050000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00030000296202d62030620306202d2502d2502922021000270001e0001d000160000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000600002f34034240342403433034420344103520032200354003f000362002d200332003320000200002000020000200002002e200002000020000200002000020000200002000020000200002000020000200
00070000375703a5703a5703a5703a5603a5403a52037500005000050000500005000050000500005000050000500005000050000500005000050000500005000050000500005000050000500005000050000500
00020000366500a650326501e650106300c620096100661000500005000d500000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000100002a64027630276202662026610276202a6202c6202f6303363035630376403a6403a6403a6403b6003e600001000010000100001000010000100001000010000100001000010000100001000010000100
000300001560033600356002f610356303b6303661033610316000060000600006000060000600006000060000600006000060000600006000060000600006000060000600006000060000600006000060000600
000600003a770397703677034770307702b77026770207701a770137600e750087400270000700007000070000700007000070000700007000070000700007000070000700007000070000700007000070000700
000600000d750107501376016770197701d77021770277702c7703077032770357700270000700007000070000700007000070000700007000070000700007000070000700007000070000700007000070000700
000500002a3302e4403034030450303503045030340304303032039300363002d300333003330000300003000030000300003002e300003000030000300003000030000300003000030000300003000030000300
000400000000018650000002665000000233001960021300276001e3001d300164000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000200002f34034340343303432034310343003530032300353003f300363002d300333003330000300003000030000300003002e300003000030000300003000030000300003000030000300003000030000300
000c0000260302a0402d05030060310703107031070310703106026030290402c0502f0603107031070310703107031060270302b0402e0503106032070320703207032070320703207032060320503204032030
000c0000267302a7402d75030760317703177031770317703176026730297402c7502f7603177031770317703177031760277302b7402e7503176032770327703277032770327703277032760327503274032730
00020000366500a650326501e650106300c620096100661000500005000d50000000376500a650346501e6500f6300c6200961006610000000000000000000000000000000000000000000000000000000000000
__music__
01 00434344
00 41034344
00 05424344
00 05424344

