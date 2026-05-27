/* [Filamentalist Cereal Enclosure] */
// objects to render
object = "base"; // [plate, base, hinge_hook, hygro_stand, mount8020, test]
//type of fitting
fitting = "ECAS04"; // [ECAS04, PC4M10, PC4M10-45deg]
// Add wall mounting to the back of the object
back_mount = true;
//Use opengrid spacing for multiconnect back mounts
opengrid = true;
//Make base taller for larger spools
tall = false;
//use the supplied gasket
gasket = true;
//Mount in base for hygrometer stand in the front
hygro_front = true;
//Mount in base for hygrometer stand in the back
hygro_back = true;

/* [Holes] */
// Bottom mounting holes
holes = true;
// holes on the left side of the base
left_holes = true;
// holes on the right side of the base
right_holes = true;
// holes in the front of the base
front_holes = true;
// holes in the center of the base
center_holes = true;
// holes in the back of the base
back_holes = true;

/* [Hygro Stand Type] */
// Type of Hygrometer shape
hygro_stand_type = "round"; // [round, rectangle]


// include <bosl2-parts/tslot.scad>
// include <bosl2-parts/multiconnect.scad>
include <BOSL2/screws.scad>
include <BOSL2/std.scad>
include <BOSL2/fnliterals.scad>

module slot(units, holes, orient, spin){
}
module hole_nub(r=5, w=10, depth=1.5, lm=5, opening=RIGHT, nut=false){
	$fn=100;
	ymove(w/2) difference(){
		union(){
			hull(){
				move([-r,0,-r]) cyl(r=r,h=w, orient=FRONT, anchor=BOTTOM);
				move([depth,-w/2,0]) cuboid([0.1,w,lm*r],  anchor=TOP+CENTER);
			};
			intersection(){
				zmove(-(lm/2)*r) rounding_edge_mask(l=lm*r, r=r-2, spin=90);
				ymove(r) hull(){
					move([-r,0,-r]) cyl(r=r,h=w, orient=FRONT, anchor=BOTTOM);
					move([depth,-w/2,0]) cuboid([0.1,w,lm*r],  anchor=TOP+CENTER);
				};
			}
			intersection(){
				ymove(-w) zmove(-(lm/2)*r) rounding_edge_mask(l=lm*r, r=r-2, spin=180);
				ymove(-w) hull(){
					move([-r,0,-r]) cyl(r=r,h=w, orient=FRONT, anchor=BOTTOM);
					move([depth,-w/2,0]) cuboid([0.1,w,lm*r],  anchor=TOP+CENTER);
				};
			}
		};
		move([-r,0,-r]) screw_hole("M3,10", orient=FRONT, anchor=BOTTOM);
		yoff = (opening==LEFT) ? 0.2 : -w-0.2;
		yorient = (opening==LEFT) ? FRONT : BACK;
		if (nut) {
			move([-r,yoff,-r]) nut_trap_inline(4.2, "M3", orient=yorient, anchor=BOTTOM);
		} else {
			move([-r,yoff,-r]) cyl(d=5.8, h=4.2, orient=yorient, anchor=BOTTOM);
		}
	}
}


module ecas04_hole(l=30){
	ecas_d=8.5;
	ecas_h=7.2;
	hole_d=4.5;

	cyl(d=ecas_d, h=ecas_h, anchor=BOTTOM)
		position(TOP) cyl(d1=ecas_d, d2=hole_d, h=ecas_d-hole_d, anchor=BOTTOM)
		position(TOP) cyl(d=hole_d, h=l-ecas_h-ecas_d+hole_d, anchor=BOTTOM);
}

function out_path(outer_l=230, outer_w=100, s=1.0) = let
 (ol=outer_l/2,
 	ow=outer_w/2,
	c = [
		[ol,0],
		[ol-s*0.15, 0.2*ow],
		[ol-s*0.35, 0.3*ow],
		[ol-s*0.6, 0.4*ow],
		[ol-s*1.2, 0.5*ow],
		[ol-s*2.1, 0.6*ow],
		[ol-s*3.6, 0.7*ow],
		[ol-s*4.6, 0.75*ow],
		[ol-s*5.3, 0.775*ow],
		[ol-s*6.0, 0.800*ow],
		[ol-s*6.7, 0.825*ow],
		[ol-s*7.7, 0.850*ow],
		[ol-s*8.8, 0.875*ow],
		[ol-s*10.1, 0.900*ow],
		[ol-s*11.8, 0.925*ow],
		[ol-s*13.8, 0.950*ow],
		[ol-s*16.8, 0.975*ow],
		[ol-s*20.8, 0.995*ow],
		[ol-s*22.8, 0.999*ow],
		[ol-s*25.0, ow],
		[0, ow]
	],
	f1=function(x) [-x[0], x[1]],
	f2=function(x) [x[0], -x[1]],
 	c2 = concat(c, map(f1, reverse(c))),
 	p = concat(c2, map(f2, reverse(c2)))
 ) p;

module shell_box(dl=0.0, dw=0.0, s=1.0, outer_l, outer_w, outer_h){
	path=out_path(outer_l-dl, outer_w-dw, s=s);
	linear_extrude(outer_h) polygon(points=smooth_path(path, method="corners", size=15, closed=true));
}

module inner_shell_box(dl=0.0, dw=0.0, s=1.0, outer_l, outer_w, outer_h, lid_depth=12, floor_h=2){
	  gap_buffer=1;
		diagonal=12.5-5.2;
		zmove(outer_h-lid_depth-gap_buffer) shell_box(dl=14.5, dw=14.5, outer_h=lid_depth+gap_buffer, outer_l=outer_l, outer_w=outer_w); //inner upper hole
		hull() {
			zmove(outer_h-lid_depth-gap_buffer) shell_box(dl=14.5, dw=14.5, outer_l=outer_l, outer_w=outer_w, outer_h=0.01); //top
			zmove(outer_h-lid_depth-gap_buffer-diagonal) shell_box(dl=4, dw=5.2, outer_l=outer_l, outer_w=outer_w, outer_h=0.01); //transition
			zmove(floor_h) shell_box(dl=4, dw=5.2, outer_l=outer_l, outer_w=outer_w, outer_h=0.01); //bottom
		};
};

module body(outer_l, outer_w, outer_h, lid_depth=12, floor_h=2, back_mount, opengrid){
	difference(){
		union(){
			shell_box(outer_l=outer_l, outer_h=outer_h, outer_w=outer_w, s=1.2);
			if (back_mount==true){
					right_half(s=300, x=outer_l/2-30) move([-outer_l/2, 0, 0]) cuboid([outer_l+8,outer_w,outer_h-8], rounding=30-18, edges="Z", anchor=LEFT+BOTTOM);
			};
		};
		inner_shell_box(lid_depth=lid_depth, floor_h=floor_h, outer_l=outer_l, outer_w=outer_w, outer_h=outer_h+0.01);
		//lid gap
		zmove(outer_h-lid_depth) difference(){
			shell_box(dl=5.0, dw=6.0, outer_l=outer_l, outer_w=outer_w, outer_h=lid_depth+0.01);
			shell_box(dl=11.0, dw=12.0, outer_l=outer_l, outer_w=outer_w, outer_h=lid_depth+0.01);
		};
	}
};

module hinge_hook(p=11.2, h=14.9){
	$fn=200;
	difference(){
		union(){
			hull(){
				cyl(d=5.8,h=h, anchor=BOTTOM);
				xmove(14) cyl(d=2.5,h=h, anchor=BOTTOM);
			};

			move([p+0.5,2.5,0]) cuboid([1.5,3.3,h], anchor=BOTTOM);
			move([p,4.3,0]) cyl(d=2.6, h=h, anchor=BOTTOM);
		};
		screw_hole("M3,16", anchor=BOTTOM);
		move([p-1.3,1.8,0]) cyl(d=2.1, h=h, anchor=BOTTOM);
	}
}

module filamentalist_cereal_base(
	gasket=true, //using the original lid's gasket
	hygro_front=true, //a holder for a hygrometer in the front
	hygro_back=true, //a holder for a hygrometer in the back
	holes=true, //holes on the bottom mount to rails with access paths
	left_holes=true, //whether to have holes on the left side
	right_holes=true, //whether to have holes on the right side
	front_holes=true, //whether to have holes in the front
	center_holes=true, //whether to have holes in the center
	back_holes=true, //whether to have holes in the back
	back_mount=true, //multi-connect slots in the back
	opengrid=true, //28mm spacing for opengrid or 25mm for multiboard
	tall=false, //a taller version, supports bigger spools, uses more filament
	fitting="PC4M10" // [ PC4M10, ECAS04 ]
){
	$fn=200;

	outer_l=234;
	outer_w=100;
	outer_h=tall ? 72 : 49;
	lid_depth= gasket ? 14.0 : 7;

	mount_or=7;
	mount_ir=4.25;
	mount_ang=-14;
	mount_ang_back=0;
	mount_depth=-2;
	mount_depth_side=mount_depth-1.0;
	mount_depth_back=mount_depth-6.0;

	stand_h = 40;
	stand_xoffs = -5;
	stand_thic = 15;
	stand_tilt = 12;

	spacing = opengrid ? 28 : 25;
	back_hole_offs = 1;
	front_hole_offs = 18;

	hole_plug_depth = (fitting=="PC4M10") ? 6 : 18 ;

	sides = concat(left_holes ? [1] : [], right_holes ? [-1] : []);
	positions = concat(front_holes ? [1] : [], center_holes ? [0] : [], back_holes ? [-1] : []);

	difference(){
		union() {
			body(outer_l=outer_l, outer_w=outer_w, outer_h=outer_h, lid_depth=lid_depth, back_mount=back_mount, opengrid=opengrid);

			//front and back hook holders
			move([-outer_l/2+0.8,-12.5,outer_h]) hole_nub(opening=RIGHT, nut=false);
			move([-outer_l/2+0.8,12.5,outer_h]) hole_nub(opening=LEFT, nut=true);
			move([outer_l/2-0.8,-12.5,outer_h]) zrot(180) hole_nub(opening=LEFT, nut=true);
			move([outer_l/2-0.8,12.5,outer_h]) zrot(180) hole_nub(opening=RIGHT, nut=false);

			//filament hole plug
			if (fitting=="PC4M10-45deg"){
				xmove(-outer_l/2+0.6) hull(){
				move([-0.6+6.2, 0, 8]) yrot(-45) cyl(d=16.5, h=17, anchor=BOTTOM);
					cyl(d=18, h=hole_plug_depth, orient=RIGHT, anchor=BOTTOM+RIGHT);
					cuboid([10,18,hole_plug_depth], orient=RIGHT, anchor=BOTTOM+RIGHT);
				}
				
			} else {
				xmove(-outer_l/2+0.6) hull(){
					cyl(d=18, h=hole_plug_depth, orient=RIGHT, anchor=BOTTOM+RIGHT);
					cuboid([10,18,hole_plug_depth], orient=RIGHT, anchor=BOTTOM+RIGHT);
				}
			};

			if (hygro_front) {
				diff() move([-outer_l/2+11.5,0,outer_h]) cuboid([9,20,15], anchor=TOP) {
						position(BOTTOM) xmove(-2.5) prismoid([0.001, 0.001], [14,20], shift=[9,0], length=20, anchor=TOP);
						position(TOP) tag("remove") zmove(0.01) cuboid([6.1,16.1,13], anchor=TOP);
					};
			};
			if (hygro_back) {
				diff() move([outer_l/2-11.5,0,outer_h]) zrot(180) cuboid([9,20,15], anchor=TOP) {
						position(BOTTOM) xmove(-2.5) prismoid([0.001, 0.001], [14,20], shift=[9,0], length=20, anchor=TOP);
						position(TOP) tag("remove") zmove(0.01) cuboid([6.1,16.1,13], anchor=TOP);
					};
			};

		  // base stand
		  xmove(stand_xoffs) 
				union(){
					difference(){
						cuboid([19.2,20,stand_h], rounding=2, anchor=BOTTOM);
						move([10,10,stand_h-7]) scale([0.6,1,1.1]) cyl(h=30.1, d=6, orient=FRONT, anchor=BACK+BOTTOM);
						move([-10,10,stand_h-7]) scale([0.6,1,1.1]) cyl(h=30.1, d=6, orient=FRONT, anchor=BACK+BOTTOM);
						zmove(stand_h) cyl(h=0.5,d=6.75, anchor=TOP) //washer
							position(BOTTOM) cyl(h=0.5,d=4.25, anchor=TOP) //brass insert guide
							position(BOTTOM) cyl(h=3.5,d=4.1, anchor=TOP) //brass insert
							position(BOTTOM) cyl(h=16,d=3, anchor=TOP); //screw hole
						hull(){
							move([stand_tilt,0,stand_h/2+3]) yrot(-15) cyl(d=10, h=180, orient=LEFT, anchor=BOTTOM);
							move([stand_tilt,0,stand_h/2-9]) yrot(-10) cyl(d=10, h=180, orient=LEFT, anchor=BOTTOM);
						};
					};
					difference(){
						xmove(-stand_tilt) prismoid([55,30], [19.2,20], h=stand_h/2,shift=[stand_tilt,0], rounding=2, anchor=BOTTOM);
						hull(){
							move([stand_tilt,0,stand_h/2+3]) yrot(-15) cyl(d=10, h=180, orient=LEFT, anchor=BOTTOM);
							move([stand_tilt,0,stand_h/2-9]) yrot(-10) cyl(d=10, h=180, orient=LEFT, anchor=BOTTOM);
						}
					};
				}
			
			if (holes){
				//shells for holes
				for ( side = sides ){ //left, right
					for (pos = positions ){ //[1, 0, -1]){ //front, center, back
						xdepth = mount_or + (((pos == -1)&&(back_mount)) ? mount_depth_back : mount_depth);
						ydepth = mount_or + ((pos == 0) ? mount_depth_side : (((pos == 1) || (!back_mount)) ? front_hole_offs : back_hole_offs));
						xrot = (pos == 0) ? side*mount_ang : ((pos == -1)&&(back_mount)) ? mount_ang_back : mount_ang;
						zrot = pos*90;
						shift = ((pos == -1)&&back_mount) ? -2 : 0;
						intersection(){
							 move([-pos*(outer_l/2-xdepth) + shift, side*(outer_w/2-ydepth), shift])
								rotate([xrot, 0, zrot])
									difference(){
										cyl(r=mount_or, h=55, anchor=BOTTOM);
										cyl(r=mount_ir, h=55, anchor=BOTTOM);
									};
								shell_box(outer_l=outer_l, outer_w=outer_w, outer_h=outer_h, s=1.2);
						};
					}
				};
			};

		};

		//filament screw hole
		if (fitting=="PC4M10") {
			move([-outer_l/2, 0, 4]) screw_hole("M10,25", thread=0.8, anchor=LEFT, orient=LEFT);
		} else if (fitting=="PC4M10-45deg") {
			move([-outer_l/2-3.5, 0, 11]) yrot(45) screw_hole("M10,18", hole_oversize=0, thread=0.8, anchor=LEFT, orient=LEFT);
			move([-outer_l/2+10, 0, 4.5]) cyl(d=11, h=18, anchor=LEFT, orient=LEFT);
		} else if (fitting=="ECAS04") {
			move([-outer_l/2, 0, 10]) rotate([0,90,0]) ecas04_hole(l = 30);
		};

		if (back_mount==true){
			//multiconnect slots
			spacing = opengrid ? 28 : 25;
			move([outer_l/2-1.7+8,0,7]) slot(units=2, holes=false, orient=RIGHT, spin=-90);
			move([outer_l/2-1.7+8,-spacing ,7]) slot(units=2, holes=false, orient=RIGHT, spin=-90);
			move([outer_l/2-1.7+8,spacing ,7]) slot(units=2, holes=false, orient=RIGHT, spin=-90);
		};

		//outside bottom mount holes
		if (holes){
			for ( side = sides ){ //left, right
				for (pos = positions ){ //[1, 0, -1]){ //front, center, back
					xdepth = mount_or + (((pos == -1)&&(back_mount)) ? mount_depth_back : mount_depth);
					ydepth = mount_or + ((pos == 0) ? mount_depth_side : (((pos == 1) || (!back_mount)) ? front_hole_offs : back_hole_offs));
					xrot = (pos == 0) ? side*mount_ang : ((pos == -1)&&(back_mount)) ? mount_ang_back : mount_ang;
					zrot = pos*90;
					shift = ((pos == -1)&&back_mount) ? -2 : 0;
				  move([-pos*(outer_l/2-xdepth) + shift, side*(outer_w/2-ydepth), 0]) screw_hole("M3,10", head="socket");
					move([-pos*(outer_l/2-xdepth) + shift, side*(outer_w/2-ydepth), shift])
						difference(){
							rotate([xrot, 0, zrot]) cyl(r=mount_ir, h=55, anchor=BOTTOM);
							move([-shift, 0, -shift]) shell_box(outer_l=outer_l, outer_w=outer_w, outer_h=2);
					};
				}
			};
		}
	}
}

module hygro_stand_round(){
	$fn=200;
	hole_x=16;
	hole_y=6;
	hole_z=13;
	slack=0.1;
	backoff=3.5;
	height=13.0;
	
	hmount_t = 8.5; //thickness of holder
	hygro_t=41.5;
	hmount_d = 13.5; //how deep the hole is
	v_off = 5; //how much higher from the top the base is
	border_size = 15.5/2; //the thickness of the lid from out to in
	l_off = 3.0; //space to pull back from front
	zmove(height) xrot(180) union(){
		difference(){
			cyl(d=hygro_t+hmount_t, h=hmount_d, anchor=BOTTOM);
			#zmove(-0.5) cyl(d=hygro_t, h=hmount_d+1, anchor=BOTTOM);
			rot_copies(n=14) zmove(-0.5) cuboid([ hygro_t+3.0, 7.0, hmount_d+1], anchor=BOTTOM);
		};
			zmove(-backoff) xmove(hmount_t/2+hygro_t/2+height/2) cuboid([hole_z-slack+height/2, hole_x-slack, hole_y-slack], anchor=LEFT+BOTTOM);
		hull(){
			xmove(hygro_t/2+3.5) cuboid([0.0001, hole_x-5-slack, hmount_d], anchor=LEFT+BOTTOM);
			zmove(-backoff) xmove(hmount_t/2+hygro_t/2+height/2) cuboid([0.0001, hole_x-slack, hole_y-slack], anchor=LEFT+BOTTOM);
		};
	};
};

module hygro_stand_rectangle(){
	$fn=200;
	hole_x=16;
	hole_y=6;
	hole_z=13;
	slack=0.1;
	backoff=3.5;
	height=13.0;
	
	hmount_t = 5.5; //thickness of holder
	hygro_l=44.6;
	hygro_w=25.6;
	hmount_d = 13.5; //how deep the hole is
	v_off = 5; //how much higher from the top the base is
	border_size = 15.5/2; //the thickness of the lid from out to in
	l_off = 3.0; //space to pull back from front
	zmove(height) xrot(180) union(){
		difference(){
			cuboid([hygro_w+hmount_t, hygro_l+hmount_t, hmount_d], rounding=1, anchor=BOTTOM);
			cuboid([hygro_w, hygro_l, hmount_d], anchor=BOTTOM);
			cuboid([ hygro_l+3.0, 7.0, hmount_d], spin=90, anchor=BOTTOM);
		};
			zmove(-backoff) xmove(hmount_t/2+hygro_w/2+height/2) cuboid([hole_z-slack+height/2, hole_x-slack, hole_y-slack], anchor=LEFT+BOTTOM);
		hull(){
			xmove(hygro_w/2+1.5) cuboid([0.0001, hole_x-2-slack, hmount_d], anchor=LEFT+BOTTOM);
			zmove(-backoff) xmove(hmount_t/2+hygro_w/2+height/2) cuboid([0.0001, hole_x-slack, hole_y-slack], anchor=LEFT+BOTTOM);
		};
	};
};

module multiconnect_mount(opengrid){
	$fn=100;
	spacing = opengrid ? 28 : 25;
	zoff=6.5;
	xoff=-1.65;
	sf=0.93;
	width=100;
	yrot(-90) union(){
		difference(){
			union(){
				move([xoff,0,zoff]) scale(sf) slot(units=2, holes=false, orient=RIGHT, spin=-90);
				move([xoff+5.75, 0 , 0]) wedge([sf*15.3, 7.0, 28.0], anchor=BOTTOM, spin=-90 );
				move([xoff,-spacing, zoff]) scale(sf) slot(units=2, holes=false, orient=RIGHT, spin=-90);
				move([xoff+5.75, -spacing , 0]) wedge([sf*15.3, 7.0, 28.0], anchor=BOTTOM, spin=-90 );
				move([xoff,spacing, zoff]) scale(sf) slot(units=2, holes=false, orient=RIGHT, spin=-90);
				move([xoff+5.75, spacing , 0]) wedge([sf*15.3, 7.0, 28.0], anchor=BOTTOM, spin=-90 );
			}
			cuboid([200,200,200], anchor=TOP);
		}
		diff() cuboid([20, width, 4], anchor=TOP, rounding=2, except=BOTTOM) {
			position(BOTTOM) prismoid([3.15, width], [5.15, width], 1.5, anchor=TOP);
			position(BOTTOM+LEFT) tag("remove") cuboid([6, width, 4], anchor=BOTTOM+LEFT) ;
			position(TOP) ymove(spacing/2) screw_hole("M3,20", head="flat", anchor=TOP);
			position(TOP) ymove(-spacing/2) screw_hole("M3,20", head="flat", anchor=TOP);
			position(TOP) ymove(spacing*3/2) screw_hole("M3,20", head="flat", anchor=TOP);
			position(TOP) ymove(-spacing*3/2) screw_hole("M3,20", head="flat", anchor=TOP);
		};
	};

}

if (object == "plate"){
  zrot(35) filamentalist_cereal_base(holes=holes, gasket=gasket, hygro_front=hygro_front, hygro_back=hygro_back, tall=tall, back_mount=back_mount, left_holes=left_holes, right_holes=right_holes, front_holes=front_holes, center_holes=center_holes, back_holes=back_holes, fitting=fitting);
	move([80, -30]) hinge_hook();
	move([80, -40]) hinge_hook();
  move([55, -65]) if (hygro_stand_type=="round") {
		hygro_stand_round();		
	} else {
		hygro_stand_rectangle();
	}
} else if (object == "base") {
  filamentalist_cereal_base(holes=holes, gasket=gasket, hygro_front=hygro_front, hygro_back=hygro_back, tall=tall, back_mount=back_mount, left_holes=left_holes, right_holes=right_holes, front_holes=front_holes, center_holes=center_holes, back_holes=back_holes, fitting=fitting);
	
} else if (object == "hinge_hook") {
	hinge_hook();
} else if (object == "hygro_stand") {
  if (hygro_stand_type=="round") {
		hygro_stand_round();		
	} else {
		hygro_stand_rectangle();
	}
} else if (object == "mount8020") {
	multiconnect_mount(opengrid=opengrid);
} else {
	echo("testing...");
}
