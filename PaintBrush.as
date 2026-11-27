package  {
	
	import flash.system.fscommand;
	import flash.display.Sprite;
	import flash.display.MovieClip;
	import flash.events.Event;
	import flash.events.MouseEvent;
	import flash.display.BitmapDataChannel;
	import flash.display.BitmapData;
	import flash.display.Bitmap;
	import flash.display.BlendMode;
	import flash.geom.Matrix;
	import flash.display.Loader;
	import flash.display.LoaderInfo;
	import flash.net.URLRequest;
	import flash.geom.ColorTransform;
	import flash.geom.Rectangle;
	import flash.net.URLLoader;
	import flash.xml.XMLDocument;
	import flash.xml.XMLNode;
	import flash.filters.DropShadowFilter;
	import flash.filters.GlowFilter;
	import fl.motion.Color;
	import flash.geom.Point;
	import flash.events.KeyboardEvent;
	import flash.ui.Keyboard;
	import flash.ui.Mouse;
	import flash.display.StageDisplayState;
	import flash.display.StageScaleMode;
	import flash.display.StageAlign;
	import flash.filters.ColorMatrixFilter;
	import flash.utils.Timer;
	import com.greensock.TweenLite;
	import com.greensock.TweenNano;
	import flash.events.TimerEvent;
	import flash.events.IOErrorEvent;
	import flash.net.*;
    import flash.utils.ByteArray;
    import flash.display.JPEGEncoderOptions;
    import flash.filesystem.FileStream;
	import flash.filesystem.File;
	import flash.filesystem.FileMode;
	import flash.printing.PrintJob;
	import flash.printing.PrintJobOptions;
	import flash.printing.PrintJobOrientation;
	import org.bytearray.smtp.mailer.SMTPMailer;
	import org.bytearray.smtp.infos.SMTPInfos;
	import org.bytearray.smtp.events.SMTPEvent;
	
	
	public class PaintBrush extends MovieClip {
		
		public var xmlLoader:URLLoader;
		
		
		public var contenido:MovieClip;
		
		public var back:MovieClip;
		public var backLoader:Loader;
		public var stencil:MovieClip;
		public var stencilLoader:Loader;
		public var precanvas:MovieClip;
		public var canvas:Bitmap;
		public var canvasBorde:Bitmap;
		public var currentBrush:MovieClip;
		public var currentBrushBorde:MovieClip;
		public var paintingBorde:Boolean=false;
		public var bordeColor:ColorTransform;
		public var bordeSize:Number=1;
		public var currentBordeSize:Number=bordeSize;
		public var currentColor:ColorTransform;
		public var brushLoader:Loader;
		public var brushReady:Boolean=false;
		public var borrando:String=null;
		public var toSave:Number=-1;
		public var dialogSave:Boolean=true;
		public var toPrint:Number=-1;
		public var dialogPrint:Boolean=true;
		public var toEmail:Number=-1;
		public var urlSave:String;
		public var filenameSave:String;
		public var flipH:Boolean=false;
		public var flipV:Boolean=false;
		public var backgroundColor:uint=0x00000000;
		public var mural:MovieClip;
		public const muralModo_drawMasks:String="drawMasks";
		public const muralModo_drawMasked:String="drawMasked";
		public const muralModo_direct:String="direct";
		public var muralModo:String=muralModo_drawMasks;
		public var muralTemp:Bitmap=null;
		public var muralFinal:Bitmap;
		public var muralMask:Sprite;
		public var muralBack:MovieClip;
		public var muralLoader:Loader;
		public var menuInicial:MenuInicial;
		public var useMenu:Boolean=false;
		public var useClearMenu:Boolean=false;
		
		public var drawing:Boolean;
		public var scale:Number;
		public var spacing:Number;
		public var oldX:Number;
		public var oldY:Number;
		public var step:Number;
		public var stepBorde:Number;
		public var grayEffect:Boolean;
		public var grayLevel:Number;
		public var graySpeed:Number;
		public var muralScaleMin:Number=0.1;
		public var muralScaleMax:Number=0.8;
		public var muralTime:Number=1;

		public var teclas:Array=new Array();
		public var onBoton:Boolean=false;
		public var onBotonTimer:Timer=new Timer(1000,1);
	
		public var UI:MovieClip;
		public var showUI:Boolean=true;
		public var adornos:MovieClip;
		public var showError:Boolean=true;
		
		public var alert:Alert;
		public var alertPrint:AlertPrint;
		public var dialog:Dialog;
		public var teclado:Teclado;
		public var bnext:boton;
		public var bprev:boton;
		public var fondos:Array=new Array();
		public var stencils:Array=new Array();
		public var menus:Array=new Array();
		public var murales:Array=new Array();
		public var pinceles:Array=new Array();
		public var iconos:Array=new Array();
		public var currentFondo:Number;
		public var currentMural:Number;
		public var glowFilter:GlowFilter;
		
		public var onDialog:Boolean=false;
		
		public var pincelTick:boton;
		public var colorTick:boton;
		public var borderTick:boton;
		public var gotasTick:boton;
		
		//gotas
		public var gotas:Boolean=false;	// soltar gotas o no
		public var size:Number=1;		// tamaño de la gota a pintar
		public var gotaSize:Number=size;	// tamaño (actual) de la gota (forzado por pincel)
		public var vel:Number=10;		// avanzar el largo total en <vel> ms.
		public var largo:Number=100;	// longitud maxima del goteo (pixeles)
		public var spacingGotas:Number=100;	// lanzar gota cada <spacing> pixels de estar pintando
		public var spacingGotasVar:Number=0.5; //variabilidad del anterior (% tanto por 1)
		public var spacingCount:Number=0; // contador para lanzar proxima gota
							
		public var scaleVar:Number=0; // %(tanto por 1) del scale
		public var largoVar:Number=0.9; // %(tanto por 1) del largo
		public var velVar:Number=1;	  //%(tanto por 1) de la velocidad
		
		public var arrayGotas:Array=new Array();
		
		
		// datos para el Email
		public var mailer:SMTPMailer=null; // mailer
		public var mail_from:String = "";
		public var mail_to:String = null;
		public var mail_server:String = "";
		public var mail_user:String = "";
		public var mail_pass:String = "";
		public var mail_subject:String = "";
		public var mail_attach:String = "capture";
		public var mail_body:String = "";
		public var mail_save:Boolean=false; // also save the image
		
		public function PaintBrush() {
			// constructor code
			addEventListener(Event.ADDED_TO_STAGE,preInit);
		}
		
		public function preInit(e:Event) {
			stage.displayState=StageDisplayState.FULL_SCREEN_INTERACTIVE;
			stage.scaleMode=StageScaleMode.NO_SCALE;
			//stage.scaleMode=StageScaleMode.EXACT_FIT;
			stage.align=StageAlign.TOP_LEFT;
			Mouse.hide();
			xmlLoader = new URLLoader();
			xmlLoader.addEventListener(Event.COMPLETE,init);
			xmlLoader.load(new URLRequest("config.xml"));
		}
		
		public function init(e:Event) {
			// initialization code
			contenido=new MovieClip();
			addChild(contenido);
			
			// BACKGROUND
			back = new MovieClip();
			contenido.addChild(back);
			stencil = new MovieClip();
			menuInicial=new MenuInicial();
			
			
			// MURAL
			muralBack = new MovieClip();
			muralBack.visible=false;
			contenido.addChild(muralBack);
			mural = new MovieClip();
			contenido.addChild(mural);
			muralMask = new Sprite();
			muralMask.graphics.beginFill(0xFFFFFF);
			muralMask.graphics.drawRect(0,0,stage.stageWidth,stage.stageHeight);
			muralMask.alpha=0;
			mural.addChild(muralMask);
			muralFinal = new Bitmap();
			muralFinal.cacheAsBitmap=true;
			mural.addChild(muralFinal);			
			
			// PRECANVAS (aloja el canvas y boder y gotas
			precanvas=new MovieClip();
			precanvas.cacheAsBitmap=true;
			contenido.addChild(precanvas);
						
			// CANVAS BORDE
			canvasBorde = new Bitmap();
			//canvasBorde.smoothing=true;
			precanvas.addChild(canvasBorde);
			
			
			// CANVAS
			canvas = new Bitmap();
			precanvas.addChild(canvas);
			//canvas.smoothing=true;

			contenido.addChild(stencil);
			
			// ADORNOS, sobre la imagen pintada
			adornos= new MovieClip();
			contenido.addChild(adornos);
			
			
			// UI
			UI = new MovieClip();
			addChild(UI);
			UI.visible=showUI;
			
			// BOTONES GENERALES (next/prev Fondo)
			onBotonTimer.addEventListener(TimerEvent.TIMER,onBotonTimerComplete);
			
			// VARS
			grayEffect=false;			
			grayLevel=0;
			graySpeed=0.01;
			currentBrush = new MovieClip();
			currentBrushBorde = new MovieClip();
			currentColor = new ColorTransform();
			scale=1;
			spacing=0.05;
			drawing = false;
			step=(currentBrush.width*scale*spacing);
			currentFondo=1;
			currentMural=1;
			pincelTick=new boton(); pincelTick.visible=false;
			colorTick=new boton(); colorTick.visible=false;
			borderTick=new boton(); borderTick.visible=false;
			gotasTick=new boton(); gotasTick.visible=false;
			
			teclas=new Array();
			
			// PARSER DE XML-CONFIG
			var xml:XMLDocument = new XMLDocument(xmlLoader.data);
			var node:XMLNode = xml.firstChild;
			node=node.firstChild;
			var defaultColor:botonColor=null;
			var defaultPincel:botonPincel=null
			while (node!=null) {
				if (node.localName=="general") {
					trace("general:");
					if (node.attributes.flipH=="true") flipH=true;
					if (node.attributes.flipV=="true") flipV=true;
					if (node.attributes.color!=undefined) {
						this.backgroundColor=Number(node.attributes.color);
						trace("  backgroundColor=0x"+this.backgroundColor.toString(16));;
					}
					if (node.attributes.error!=undefined) showError=(node.attributes.error=="true");
					var general:XMLNode = node.firstChild;
					while (general!=null) {
						if (general.localName=="clear") {
							var bclear:boton = new boton();
							bclear.setIcon(general.attributes.icon);
							bclear.x=stage.stageWidth*general.attributes.x;
							bclear.y=stage.stageHeight*general.attributes.y;
							if (general.attributes.scale) bclear.scaleX=bclear.scaleY=general.attributes.scale;
							bclear.setAction(MouseEvent.MOUSE_OVER, canvasClear); //MOUSE_DOWN ROLL_OUT MOUSE_OVER
							if (general.attributes.tecla!=undefined) teclas.push({key:general.attributes.tecla, action:bclear});
							if (general.attributes.menu!=undefined) useClearMenu=(general.attributes.menu=="true");
							UI.addChild(bclear);
						} else if (general.localName=="save") {
							var bsave:boton = new boton();
							bsave.setIcon(general.attributes.icon);
							bsave.x=stage.stageWidth*general.attributes.x;
							bsave.y=stage.stageHeight*general.attributes.y;
							if (general.attributes.scale) bsave.scaleX=bsave.scaleY=general.attributes.scale;
							if (general.attributes.url) urlSave=general.attributes.url;
							if (general.attributes.filename) filenameSave=general.attributes.filename;
							if (general.attributes.dialog!=null) dialogSave=(general.attributes.dialog=="true");
							if (dialogSave) { // save CON dialogo
								bsave.setAction(MouseEvent.MOUSE_OVER, function(){(dialog as Dialog).activar(Dialog.MODO_GRABAR);} ); //MOUSE_DOWN ROLL_OUT MOUSE_OVER
							} else { // save SIN dialogo
								bsave.setAction(MouseEvent.MOUSE_OVER, canvasPreSave);
								//canvasPreSave(null);
							}
							if (general.attributes.tecla!=undefined) teclas.push({key:general.attributes.tecla, action:bsave});
							UI.addChild(bsave);
						} else if (general.localName=="print") {
							var bprint:boton = new boton();
							bprint.setIcon(general.attributes.icon);
							bprint.x=stage.stageWidth*general.attributes.x;
							bprint.y=stage.stageHeight*general.attributes.y;
							if (general.attributes.scale) bprint.scaleX=bprint.scaleY=general.attributes.scale;
							if (general.attributes.dialog!=null) dialogPrint=(general.attributes.dialog=="true");
							if (dialogPrint) { // print CON dialogo
								bprint.setAction(MouseEvent.MOUSE_OVER, function(){(dialog as Dialog).activar(Dialog.MODO_IMPRIMIR);} );
							} else { // print SIN dialogo
								bprint.setAction(MouseEvent.MOUSE_OVER, canvasPrePrint);
							}
							if (general.attributes.tecla!=undefined) teclas.push({key:general.attributes.tecla, action:bprint});
							UI.addChild(bprint);
						} else if (general.localName=="email") {
							var bemail:boton = new boton();
							bemail.setIcon(general.attributes.icon);
							bemail.x=stage.stageWidth*general.attributes.x;
							bemail.y=stage.stageHeight*general.attributes.y;
							if (general.attributes.scale) bemail.scaleX=bemail.scaleY=general.attributes.scale;
							bemail.setAction(MouseEvent.MOUSE_OVER, canvasPrePreEmail );
							if (general.attributes.tecla!=undefined) teclas.push({key:general.attributes.tecla, action:bemail});
							if (general.attributes.save=="true") this.mail_save=true;
							UI.addChild(bemail);
							var mail:XMLNode = general.firstChild;
							while (mail!=null) {
								if (mail.localName=="account") {
									if (mail.attributes.server!=null) mail_server=mail.attributes.server;
									if (mail.attributes.user!=null) mail_user=mail.attributes.user;
									if (mail.attributes.pass!=null) mail_pass=mail.attributes.pass;
									if (mail.attributes.save=="true") this.mail_save=true;
								} else if (mail.localName=="content") {
									if (mail.attributes.subject!=null) mail_subject=mail.attributes.subject;
									if (mail.attributes.from!=null) mail_from=mail.attributes.from;
									if (mail.attributes.body!=null) mail_body=mail.attributes.body;
									if (mail.attributes.attach!=null) mail_attach=mail.attributes.attach;
									if (mail.attributes.to!=null) mail_to=mail.attributes.to;
									if (mail.attributes.save=="true") this.mail_save=true;
								}
								mail=mail.nextSibling;
							}
						} else if (general.localName=="borde") {
							var bborde:botonBorde = new botonBorde();
							bborde.setIcon(general.attributes.icon);
							bborde.x=stage.stageWidth*general.attributes.x;
							bborde.y=stage.stageHeight*general.attributes.y;
							if (general.attributes.scale) bborde.scaleX=bborde.scaleY=general.attributes.scale;
							if (general.attributes.scale) borderTick.scaleX=borderTick.scaleY=general.attributes.scale;
							bordeColor=new ColorTransform(general.attributes.r,general.attributes.g,general.attributes.b);
							if (general.attributes.size!=null) bordeSize=general.attributes.size;
							if (general.attributes.alpha!=null) canvasBorde.alpha=general.attributes.alpha;
							if (general.attributes.tick!=undefined) borderTick.setIcon(general.attributes.tick);
							bborde.setAction(MouseEvent.MOUSE_MOVE, canvasBordeSwap); //MOUSE_DOWN ROLL_OUT MOUSE_OVER
							borderTick.setAction(MouseEvent.MOUSE_MOVE, canvasBordeSwap); //MOUSE_DOWN ROLL_OUT MOUSE_OVER
							borderTick.x=bborde.x;borderTick.y=bborde.y;
							if (general.attributes.tecla!=undefined) teclas.push({key:general.attributes.tecla, action:bborde});
							UI.addChild(bborde);
							if (general.attributes.init=="true") paintingBorde=true;
						} else if (general.localName=="gotas") {
							gotas=false;
							size=1; vel=1; largo=100; spacingGotas=100;
							var bgotas:botonBorde = new botonBorde();
							if (general.attributes.icon) bgotas.setIcon(general.attributes.icon);
							if (general.attributes.x) bgotas.x=stage.stageWidth*general.attributes.x;
							if (general.attributes.y) bgotas.y=stage.stageHeight*general.attributes.y;
							if (general.attributes.scale) bgotas.scaleX=bgotas.scaleY=general.attributes.scale;
							if (general.attributes.scale) gotasTick.scaleX=gotasTick.scaleY=general.attributes.scale;
							if (general.attributes.tick!=undefined) gotasTick.setIcon(general.attributes.tick);
							bgotas.setAction(MouseEvent.MOUSE_MOVE, gotasSwap); //MOUSE_DOWN ROLL_OUT MOUSE_OVER
							gotasTick.setAction(MouseEvent.MOUSE_MOVE, gotasSwap); //MOUSE_DOWN ROLL_OUT MOUSE_OVER
							gotasTick.x=bgotas.x;gotasTick.y=bgotas.y;
							if (general.attributes.tecla!=undefined) teclas.push({key:general.attributes.tecla, action:bgotas});
							UI.addChild(bgotas);
							
							if (general.attributes.init=="true") gotas=true;
							if (general.attributes.size!=null) size=general.attributes.size;
							if (general.attributes.vel!=null) vel=general.attributes.vel;
							if (general.attributes.largo!=null) largo=general.attributes.largo;
							if (general.attributes.spacing!=null) spacingGotas=general.attributes.spacing;
							if (general.attributes.spacingVar!=null) spacingGotasVar=general.attributes.spacingVar;
							if (general.attributes.sizeVar!=null) scaleVar=general.attributes.sizeVar;
							if (general.attributes.largoVar!=null) largoVar=general.attributes.largoVar;
							if (general.attributes.velVar!=null) velVar=general.attributes.velVar;
						} else if (general.localName=="gray") {
							var bgray:boton = new boton();
							if (general.attributes.icon) bgray.setIcon(general.attributes.icon);
							if (general.attributes.x) bgray.x=stage.stageWidth*general.attributes.x;
							if (general.attributes.y) bgray.y=stage.stageHeight*general.attributes.y;
							if (general.attributes.scale) bgray.scaleX=bgray.scaleY=general.attributes.scale;
							if (general.attributes.time) graySpeed=1/(general.attributes.time*stage.frameRate);
							bgray.setAction(MouseEvent.MOUSE_MOVE, graySwap);
							if (general.attributes.tecla!=undefined) teclas.push({key:general.attributes.tecla, action:bgray});
							UI.addChild(bgray);
						}
						general=general.nextSibling;
					}
				}
				if (node.localName=="murales") {
					var bmural:boton = new boton();
					if (node.attributes.icon) bmural.setIcon(node.attributes.icon);
					if (node.attributes.x) bmural.x=stage.stageWidth*node.attributes.x;
					if (node.attributes.y) bmural.y=stage.stageHeight*node.attributes.y;
					if (node.attributes.scale) bmural.scaleX=bmural.scaleY=node.attributes.scale;
					if (node.attributes.time) muralTime=node.attributes.time;
					if (node.attributes.scaleMin) muralScaleMin=node.attributes.scaleMin;
					if (node.attributes.scaleMax) muralScaleMax=node.attributes.scaleMax;
					if (node.attributes.mode) muralModo=node.attributes.mode;
					bmural.setAction(MouseEvent.MOUSE_OVER, muralLaunch);
					if (node.attributes.tecla!=undefined) teclas.push({key:node.attributes.tecla, action:bmural});
					UI.addChild(bmural);
					trace("murales:");
					murales = new Array();
					var mur:XMLNode = node.firstChild;
					while (mur!=null) {
						if (mur.localName=="mural") {
							murales.push(mur.attributes.url);
							trace("   "+mur.attributes.url);
						} else if (mur.localName=="next") {
							var bmurnext:boton = new boton();
							bmurnext.setAction(MouseEvent.MOUSE_MOVE, nextMural);
							//bnext.setAction(MouseEvent.ROLL_OUT, nextExFondo);
							if (mur.attributes.icon) bmurnext.setIcon(mur.attributes.icon);
							if (mur.attributes.x) bmurnext.x=stage.stageWidth*mur.attributes.x;
							if (mur.attributes.y) bmurnext.y=stage.stageHeight*mur.attributes.y;
							if (mur.attributes.scale!=null) bmurnext.scaleX=bmurnext.scaleY=mur.attributes.scale;
							if (mur.attributes.tecla!=undefined) teclas.push({key:mur.attributes.tecla, action:bmurnext});
							trace ("next tecla: "+mur.attributes.tecla);
							UI.addChild(bmurnext);
						} else if (mur.localName=="prev") {
							var bmurprev = new boton();
							bmurprev.setAction(MouseEvent.MOUSE_MOVE, prevMural);
							//bprev.setAction(MouseEvent.ROLL_OUT, prevExFondo);
							if (mur.attributes.icon) bmurprev.setIcon(mur.attributes.icon);
							if (mur.attributes.x) bmurprev.x=stage.stageWidth*mur.attributes.x;
							if (mur.attributes.y) bmurprev.y=stage.stageHeight*mur.attributes.y;
							if (mur.attributes.scale!=null) bmurprev.scaleX=bmurprev.scaleY=mur.attributes.scale;
							if (mur.attributes.tecla!=undefined) teclas.push({key:mur.attributes.tecla, action:bmurprev});
							trace ("prev tecla: "+mur.attributes.tecla);
							UI.addChild(bmurprev);
						} else if (mur.localName=="mask") {
							if (mur.attributes.mode!=null) this.muralModo=mur.attributes.mode;
							if (this.muralModo==this.muralModo_drawMasks) {
								// muralModo_drawMasks (default)
								// hacer que el mural (dibujado+lanzado) enmascare al fondoMural
								muralBack.mask=mural;
								mural.addChild(muralMask);
							} else if (this.muralModo==this.muralModo_drawMasked) {
								// el fondoMural es quien enmascara lo dibujado+lanzado (mural)
								trace("FONDO ENMASCARA DIBUJADO");
								mural.mask=muralBack;
							} else if (this.muralModo==this.muralModo_direct) {
								// lo que dibuja enmascara (directamente) al fondo (sin lanzar)
								trace("MASK DIRECT");
								muralBack.mask=precanvas;
								precanvas.cacheAsBitmap=true;
								precanvas.addChild(muralMask); // para mostrar todo el canvas completo (full showed)
							}
							muralBack.visible=true;
							muralBack.cacheAsBitmap=true;
							mural.cacheAsBitmap=true;
							var bmuralmask:boton=new boton();
							bmuralmask.setAction(MouseEvent.MOUSE_OVER, muralMaskTransition);
							if (mur.attributes.icon) bmuralmask.setIcon(mur.attributes.icon);
							if (mur.attributes.x) bmuralmask.x=stage.stageWidth*mur.attributes.x;
							if (mur.attributes.y) bmuralmask.y=stage.stageHeight*mur.attributes.y;
							if (mur.attributes.scale!=null) bmuralmask.scaleX=bmuralmask.scaleY=mur.attributes.scale;
							if (mur.attributes.tecla!=undefined) teclas.push({key:mur.attributes.tecla, action:bmuralmask});
							trace ("tecla mostrar mural: "+mur.attributes.tecla);
							UI.addChild(bmuralmask);
						}
						mur=mur.nextSibling;
					}
				}
				if (node.localName=="fondos") {
					trace("fondos:");
					fondos = new Array();
					stencils = new Array();
					menus = new Array();
					var fondo:XMLNode = node.firstChild;
					while (fondo!=null) {
						if (fondo.localName=="fondo") {
							fondos.push(fondo.attributes.url);
							trace("   f: "+fondo.attributes.url);
							if (fondo.attributes.stencil!=null) {
								stencils.push(fondo.attributes.stencil);
								trace("      s: "+fondo.attributes.stencil);
							} else stencils.push(null);
							if (fondo.attributes.menu!=null) {
								menus.push(fondo.attributes.menu);
								trace("      m: "+fondo.attributes.menu);
							} else menus.push(null);
						} else if (fondo.localName=="next") {
							bnext = new boton();
							//bnext.setAction(MouseEvent.ROLL_OVER, nextFondo);
							bnext.setAction(MouseEvent.MOUSE_MOVE, nextFondo);
							//bnext.setAction(MouseEvent.ROLL_OUT, nextExFondo);
							if (fondo.attributes.icon) bnext.setIcon(fondo.attributes.icon);
							if (fondo.attributes.x) bnext.x=stage.stageWidth*fondo.attributes.x;
							if (fondo.attributes.y) bnext.y=stage.stageHeight*fondo.attributes.y;
							if (fondo.attributes.scale!=null) bnext.scaleX=bnext.scaleY=fondo.attributes.scale;
							if (fondo.attributes.tecla!=undefined) teclas.push({key:fondo.attributes.tecla, action:bnext});
							trace ("next tecla: "+fondo.attributes.tecla);
							UI.addChild(bnext);
						} else if (fondo.localName=="prev") {
							bprev = new boton();
							//bprev.setAction(MouseEvent.ROLL_OVER, prevFondo);
							bprev.setAction(MouseEvent.MOUSE_MOVE, prevFondo);
							//bprev.setAction(MouseEvent.ROLL_OUT, prevExFondo);
							if (fondo.attributes.icon) bprev.setIcon(fondo.attributes.icon);
							if (fondo.attributes.x) bprev.x=stage.stageWidth*fondo.attributes.x;
							if (fondo.attributes.y) bprev.y=stage.stageHeight*fondo.attributes.y;
							if (fondo.attributes.scale!=null) bprev.scaleX=bprev.scaleY=fondo.attributes.scale;
							if (fondo.attributes.tecla!=undefined) teclas.push({key:fondo.attributes.tecla, action:bprev});
							trace ("prev tecla: "+fondo.attributes.tecla);
							UI.addChild(bprev);
						} else if (fondo.localName=="menu") {
							useMenu=true;
							if (fondo.attributes.ancho!=null) menuInicial.numPaneles=Number(fondo.attributes.ancho);
							if (fondo.attributes.alto!=null) menuInicial.numFilas=Number(fondo.attributes.alto);
							if (fondo.attributes.fondo!=null) menuInicial.fondoUrl=fondo.attributes.fondo;
							if (fondo.attributes.centerlast!=null) menuInicial.centerlast=(String(fondo.attributes.centerlast).toLowerCase()=="true");
							if (fondo.attributes.top!=null) menuInicial.top=Number(fondo.attributes.top);
							if (fondo.attributes.bottom!=null) menuInicial.bottom=Number(fondo.attributes.bottom);
							if (fondo.attributes.left!=null) menuInicial.left=Number(fondo.attributes.left);
							if (fondo.attributes.right!=null) menuInicial.right=Number(fondo.attributes.right);

							var bmenu:boton = new boton();
							bmenu.setIcon(fondo.attributes.icon);
							bmenu.x=stage.stageWidth*fondo.attributes.x;
							bmenu.y=stage.stageHeight*fondo.attributes.y;
							if (fondo.attributes.scale) bmenu.scaleX=bmenu.scaleY=fondo.attributes.scale;
							bmenu.setAction(MouseEvent.MOUSE_OVER, canvasClearMenu); //MOUSE_DOWN ROLL_OUT MOUSE_OVER
							if (fondo.attributes.tecla!=undefined) teclas.push({key:fondo.attributes.tecla, action:bmenu});
							UI.addChild(bmenu);
						}
						fondo=fondo.nextSibling;
					}
				}
				if (node.localName=="pinceles") {
					trace("pinceles:");
					var globalSpacing:Number=spacing;
					var globalScale:Number=scale;
					if (node.attributes.spacing!=undefined) globalSpacing=node.attributes.spacing;
					if (node.attributes.size!=undefined) globalScale=node.attributes.size;
					if (node.attributes.icon!=undefined) pincelTick.setIcon(node.attributes.icon);
					if (node.attributes.scale!=null) pincelTick.scaleX=pincelTick.scaleY=node.attributes.scale;
					pinceles=new Array();
					var pincel:XMLNode = node.firstChild;
					while (pincel!=null) {
						if (pincel.localName=="pincel") {
							pinceles.push(pincel.attributes.url);
							trace("   "+pincel.attributes.url+"  / "+pincel.attributes.icon);
							
							var botonUI:botonPincel = new botonPincel();
							botonUI.setBrush(pinceles.length-1,pincel.attributes.icon);
							botonUI.x=stage.stageWidth*pincel.attributes.x;
							botonUI.y=stage.stageHeight*pincel.attributes.y;
							if (pincel.attributes.scale!=null) botonUI.scaleX=botonUI.scaleY=pincel.attributes.scale;
							UI.addChild(botonUI);
							if (pincel.attributes.goma!=null && pincel.attributes.goma=="true") botonUI.setGoma(true);
							if (pincel.attributes.tecla!=undefined) teclas.push({key:pincel.attributes.tecla, action:botonUI});
							if (pincel.attributes.spacing!=undefined) botonUI.spacing=pincel.attributes.spacing; else botonUI.spacing=globalSpacing;
							if (pincel.attributes.size!=undefined) botonUI.size=pincel.attributes.size; else botonUI.size=globalScale;
							
							if (pincel.attributes.bordeSize!=null) botonUI.setBordeSize(pincel.attributes.bordeSize);
							if (pincel.attributes.gotaSize!=null) botonUI.setGotaSize(pincel.attributes.gotaSize);
							if (pincel.attributes.forceBorde!=null) botonUI.setForceBorde(pincel.attributes.forceBorde=="true");
							if (pincel.attributes.forceGotas!=null) botonUI.setForceGotas(pincel.attributes.forceGotas=="true");
							
							if (pincelTick.visible==false) {
								pincelTick.visible=true;
								pincelTick.x=botonUI.x;
								pincelTick.y=botonUI.y;
							}
							if (pincel.attributes.enabled=="true") defaultPincel=botonUI;
						}
						pincel=pincel.nextSibling;
					}
				}
				if (node.localName=="colores") {
					trace("colores:");
					if (node.attributes.icon!=undefined) colorTick.setIcon(node.attributes.icon);
					if (node.attributes.scale!=null) colorTick.scaleX=colorTick.scaleY=node.attributes.scale;
					var color:XMLNode = node.firstChild;
					while (color!=null) {
						if (color.localName=="color") {
							trace("   "+color.attributes.r+","+color.attributes.g+","+color.attributes.b+"  / "+color.attributes.icon);
							var colorUI:botonColor = new botonColor();
							colorUI.setColor(color.attributes.r,color.attributes.g,color.attributes.b,color.attributes.icon,(color.attributes.tint=="true"));
							colorUI.x=stage.stageWidth*color.attributes.x;
							colorUI.y=stage.stageHeight*color.attributes.y;
							if (color.attributes.scale!=null) colorUI.scaleX=colorUI.scaleY=color.attributes.scale;
							UI.addChild(colorUI);
							if (color.attributes.tecla!=undefined) teclas.push({key:color.attributes.tecla, action:colorUI});
							//primer color
							if (colorTick.visible==false) {
								currentColor=colorUI.color;
								colorTick.visible=true;
								colorTick.x=colorUI.x;
								colorTick.y=colorUI.y;
							}
							if (color.attributes.enabled=="true") defaultColor=colorUI;
						}
						color=color.nextSibling;
					}
				}
				if (node.localName=="adornos") {
					trace("adornos: ");
					var adorno:XMLNode = node.firstChild;
					while (adorno!=null) {
						if (adorno.localName=="adorno") {
							var tadorno:boton = new boton();
							tadorno.setIcon(adorno.attributes.url);
							tadorno.x=stage.stageWidth*adorno.attributes.x;
							tadorno.y=stage.stageHeight*adorno.attributes.y;
							if (adorno.attributes.scale) tadorno.scaleX=tadorno.scaleY=adorno.attributes.scale;
							tadorno.addEventListener(MouseEvent.MOUSE_DOWN, startDrawing);
							tadorno.addEventListener(MouseEvent.MOUSE_MOVE, draw);
							tadorno.addEventListener(MouseEvent.MOUSE_UP, stopDrawing);
							adornos.addChild(tadorno);
						}
						adorno=adorno.nextSibling;
					}
				}
				node=node.nextSibling;
			}
			// fin PARSER DE XML-CONFIG
			UI.addChild(pincelTick);
			UI.addChild(colorTick);
			UI.addChild(borderTick);
			UI.addChild(gotasTick);
			alert=new Alert();
			alert.x=stage.stageWidth/2;
			alert.y=stage.stageHeight/2;
			alert.visible=false;
			UI.addChild(alert);
			alertPrint=new AlertPrint();
			alertPrint.x=stage.stageWidth/2;
			alertPrint.y=stage.stageHeight/2;
			alertPrint.visible=false;
			UI.addChild(alertPrint);
			dialog=new Dialog();
			dialog.x=stage.stageWidth/2;
			dialog.y=stage.stageHeight/2;
			UI.addChild(dialog);
			teclado=new Teclado();
			teclado.x=stage.stageWidth/2;
			teclado.y=stage.stageHeight/2;
			UI.addChild(teclado);
			if (useMenu) {
				this.addChild(menuInicial);
			}
			
			//set fondo & brush (& mural) (& stencil)
			canvasClear();
			borderTick.visible=paintingBorde;
			gotasTick.visible=gotas;
			backLoader = new Loader();
			backLoader.contentLoaderInfo.addEventListener(Event.COMPLETE, fondoLoaded);
			backLoader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, IOerror);
			stencilLoader = new Loader();
			stencilLoader.contentLoaderInfo.addEventListener(Event.COMPLETE, stencilLoaded);
			stencilLoader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, IOerror);
			currentFondo=fondos.length;
			nextFondo(null);
			muralLoader = new Loader();
			muralLoader.contentLoaderInfo.addEventListener(Event.COMPLETE, muralLoaded);
			muralLoader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, IOerror);
			currentMural=murales.length;
			nextMural(null);
			brushLoader = new Loader();
			brushLoader.contentLoaderInfo.addEventListener(Event.COMPLETE, brushLoaded);
			brushLoader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, IOerror);
			loadBrush(0);
			// activar colore y pincel por defecto
			if (defaultColor!=null) TweenNano.delayedCall(1,(defaultColor as boton).callAction);
			if (defaultPincel!=null) TweenNano.delayedCall(1,(defaultPincel as boton).callAction);
			
			// hacer flip segun la config
			aplicarFlips();
			
			// EVENTS
			contenido.addEventListener(MouseEvent.MOUSE_DOWN, startDrawing);
			contenido.addEventListener(MouseEvent.MOUSE_MOVE, draw);
			contenido.addEventListener(MouseEvent.MOUSE_UP, stopDrawing);
			contenido.addEventListener(MouseEvent.MOUSE_OUT, stopDrawing);
			contenido.addEventListener(MouseEvent.MOUSE_OVER, startDrawing);
			
			stage.addEventListener(KeyboardEvent.KEY_DOWN, tecla);
			stage.addEventListener(Event.ENTER_FRAME, wait);
			
			canvasClear();
		}
		
		public function IOerror(e:IOErrorEvent=null) {
			if (showError) showAlert(e.text);
		}
		
		function showAlert(mensaje:String) {
			var sa:ShowAlert=new ShowAlert();
			sa.label.text=mensaje;
			sa.x=stage.stageWidth*0.5;
			sa.y=stage.stageHeight*0.5;
			this.addChild(sa);
		}
		
		function aplicarFlips(activar:Boolean=true) {
			if (activar) {
				// (UI.)
				if (flipH) {this.x=stage.stageWidth; this.scaleX=-1;}
				if (flipV) {this.y=stage.stageHeight; this.scaleY=-1;}
			} else {
				this.scaleX=1; this.x=0;
				this.scaleY=1; this.y=0;
			}
		}
		
		function tecla(e:KeyboardEvent) {
			if (!onDialog) {
				if (e.keyCode == Keyboard.SPACE) {
					showUI=!showUI;
					UI.visible=showUI;
				}
				if (e.keyCode == Keyboard.ENTER) {
					canvasSave(null);
				}
				var ev:String=String.fromCharCode(e.charCode).toLowerCase();
				var evk:uint=e.keyCode;
				for (var i:uint=0;i<teclas.length;i++) {
					var temp:Object=teclas[i];
					var tempk:String=temp.key as String;
					if (tempk.length>1) {	// 2 digitos o mas... keyCode (from 00 to 255)
						if (Number(tempk)==evk) {
							(temp.action as boton).callAction();
						}
					} else {	// 1 caracter, usarlo como tecla tal cual (charCode)
						if (tempk.toLowerCase()==ev) {
							(temp.action as boton).callAction();
						}
					}
				}
			}
		}
		
		function fondoLoaded(e:Event):void {
		   while (back.numChildren>0)	back.removeChildAt(0);
		   var myBitmapData:BitmapData = new BitmapData(backLoader.width, backLoader.height);
		   myBitmapData.draw(backLoader);
		   var myBitmap:Bitmap = new Bitmap();
		   myBitmap.bitmapData = myBitmapData;
		   myBitmap.scaleX=(stage.stageWidth/backLoader.width);
		   myBitmap.scaleY=(stage.stageHeight/backLoader.height);
		   myBitmap.smoothing=true;
		   back.addChild(myBitmap); 
		}
		
		function stencilLoaded(e:Event):void {
			while (stencil.numChildren>0) stencil.removeChildAt(0);
			var myBitmapData:BitmapData = new BitmapData(stencilLoader.width, stencilLoader.height, true, 0x00000000);
			myBitmapData.draw(stencilLoader);
			var myBitmap:Bitmap = new Bitmap();
			myBitmap.bitmapData = myBitmapData;
			myBitmap.scaleX=(stage.stageWidth/stencilLoader.width);
			myBitmap.scaleY=(stage.stageHeight/stencilLoader.height);
			myBitmap.smoothing=true;
			stencil.addChild(myBitmap);
			stencil.visible=true;
		}
		
		public function onBotonTimerComplete(e:Event=null) {
			onBotonTimer.stop();
			onBoton=false;
		}
		
		public function nextFondo(e:Event) {
			if (!onBoton || e==null ) {
				onBoton=(e!=null);
				trace("next fondo");
				currentFondo++;
				if (currentFondo>fondos.length) currentFondo=1;
				cargarFondo(currentFondo);
				if (onBoton) onBotonTimer.start();
			}
		}
		
		public function cargarFondo(_currentFondo:Number) {
			currentFondo=_currentFondo;
			backLoader.load(new URLRequest(fondos[currentFondo-1]));
			if (stencils[currentFondo-1]!=null)
				stencilLoader.load(new URLRequest(stencils[currentFondo-1]));
			else stencil.visible=false;
		}
		
		public function prevFondo(e:Event) {
			if (!onBoton || e==null ) {
				onBoton=(e!=null);
				trace("prev fondo");
				currentFondo--;
				if (currentFondo<=0) currentFondo=fondos.length;
				backLoader.load(new URLRequest(fondos[currentFondo-1]));
				if (stencils[currentFondo-1]!=null)
					stencilLoader.load(new URLRequest(stencils[currentFondo-1]));
				else stencil.visible=false;
				if (onBoton) onBotonTimer.start();
			}
		}
		
		public function nextMural(e:Event) {
			if (!onBoton || e==null ) {
				if (murales.length<1) return;
				onBoton=(e!=null);
				trace("next mural");
				currentMural++;
				if (currentMural>murales.length) currentMural=1;
				muralLoader.load(new URLRequest(murales[currentMural-1]));
				if (onBoton) onBotonTimer.start();
			}
		}
		
		public function prevMural(e:Event) {
			if (!onBoton || e==null ) {
				if (murales.length<1) return;
				onBoton=(e!=null);
				trace("prev mural");
				currentMural--;
				if (currentMural<=0) currentMural=murales.length;
				muralLoader.load(new URLRequest(murales[currentMural-1]));
				if (onBoton) onBotonTimer.start();
			}
		}
		
		function muralLoaded(e:Event):void {
		   while (muralBack.numChildren>0)	muralBack.removeChildAt(0);
		   var myBitmapData:BitmapData = new BitmapData(muralLoader.width, muralLoader.height, true, 0x00000000);
		   myBitmapData.draw(muralLoader);
		   var myBitmap:Bitmap = new Bitmap;
		   myBitmap.bitmapData = myBitmapData;
		   myBitmap.scaleX=(stage.stageWidth/muralLoader.width);
		   myBitmap.scaleY=(stage.stageHeight/muralLoader.height);
		   myBitmap.smoothing=true;
		   muralBack.addChild(myBitmap); 
		}
		
		
		public function canvasBordeSwap(e:Event) {
			if (!onBoton || e==null ) {
				onBoton=(e!=null);
				trace("borde swap: ");
				paintingBorde=!paintingBorde;
				borderTick.visible=paintingBorde;
				if (onBoton) onBotonTimer.start();
			}
		}
		
		public function canvasClear(conservarMural:Object=null) {
			trace("clear");
			for (var i:int=0;i<arrayGotas.length;i++) {
				(arrayGotas[i] as Gota).kill();
			}
			arrayGotas=new Array();
			var temp:BitmapData = new BitmapData(stage.stageWidth,stage.stageHeight,true,backgroundColor); 
			canvas.bitmapData = temp;
			canvas.cacheAsBitmap=true;
			var temp2:BitmapData = new BitmapData(stage.stageWidth,stage.stageHeight,true,backgroundColor);
			canvasBorde.bitmapData = temp2;
			spacingCount=0;
			var b:Boolean=(conservarMural as Boolean);
			if (b==false) {
				trace("BORRAR MURAL");
				muralFinal.bitmapData=null;
				muralMask.alpha=0;
				// lanzar MenuInicial
				if (useMenu && useClearMenu) menuInicial.activar();
			}
		}
		
		public function canvasClearMenu(e:Event=null) {
			canvasClear(false);
			if (!useClearMenu)	menuInicial.activar(); // por si no se ha lanzado automaticamente
		}
		
		public function canvasPrePrint(e:Event=null) {
			trace("PrintJob.isSupported: "+PrintJob.isSupported);
			if (!PrintJob.isSupported) return; // si no se puede imprimir, ignorar todo lo siguiente
			if (toPrint<=-1 && !onBoton ) {
				onBoton=(e!=null);
				drawing = false;
				brushReady=false;
				toPrint=5;
				UI.visible=false;
				aplicarFlips(false);
			}
		}
		
		public function canvasPrint(e:Event) {
			UI.visible=false;
			toPrint=-1;
			trace("print canvas");

			//ssCore.Printer.printWindow({x:0, y:0, width:stage.stageWidth, height:stage.stageHeight, center:true, clientOnly:true, fitToPage:true}); //
			
			var printcanvas:Sprite=new Sprite();
			printcanvas.addChild(new Bitmap(getCanvasBitmap()));
										 
			var printJob:PrintJob=new PrintJob();
			printJob.orientation=PrintJobOrientation.LANDSCAPE
			var options:PrintJobOptions = new PrintJobOptions(); 
			options.printAsBitmap = true; 
			if (printJob.start2(null,false)) {
				var printArea:Rectangle=printJob.printableArea;
				// scale to full-fill the page
				trace("printcanvas: "+printcanvas.width+"x"+printcanvas.height);
				trace("printarea: "+printArea.width+"x"+printArea.height);
				printcanvas.scaleX=printArea.width/printcanvas.width;
				printcanvas.scaleY=printcanvas.scaleX; // no-deform scale
				trace("printscale: "+printcanvas.scaleX+"x"+printcanvas.scaleY);
				trace("printcanvas: "+printcanvas.width+"x"+printcanvas.height);
				var marginH:Number=(printArea.width-printcanvas.width)*0.5;
				var marginV:Number=(printArea.height-printcanvas.height)*0.5;
				trace("marginW&H: "+marginH+"x"+marginV);
				// center vertically & horizontally (rect coords, in original printcanvas pixels  so... /printcanvas.scale )
				var centerRect:Rectangle=new Rectangle(-marginH/printcanvas.scaleX,-marginV/printcanvas.scaleY,(printcanvas.width+marginH)/printcanvas.scaleX,(printcanvas.height+marginV)/printcanvas.scaleY);
				// send page
				printJob.addPage(printcanvas,centerRect,options);
				// send to printer
				printJob.send();
			}
			
			//TweenNano.delayedCall(0.5,canvasPostPrint);
			canvasPostPrint(); // inmediate
		}
		
		public function canvasPostPrint() {
			aplicarFlips(true);
			UI.visible=showUI;
			if (dialogPrint) {
				alertPrint.gotoAndPlay(1);
			}
			brushReady=true;
			if (onBoton) onBotonTimer.start();
		}
		
		public function canvasPreSave(e:Event) {
			if (toSave<=-1 && !onBoton) {
				onBoton=(e!=null);
				drawing = false;
				brushReady=false;
				toSave=5;
				UI.visible=false;
				aplicarFlips(false);
			}
		}
				
		public function canvasSave(e:Event) {
				UI.visible=false;
				toSave=-1;
				trace("save canvas");
				
				// capture
				var bytearray:ByteArray=getEncodedCanvas();
				// & save
				var filename:String=saveJpegFile(bytearray);
				
				UI.visible=showUI;
				aplicarFlips(true);
				if (dialogSave) {
					alert.label.text=filename;
					alert.gotoAndPlay(1);
				}
				brushReady=true;
				if (onBoton) onBotonTimer.start();
		}
		
		public function getEncodedCanvas():ByteArray {
			var bitmapData:BitmapData=getCanvasBitmap();
			var bytearray:ByteArray = new ByteArray();
			bitmapData.encode(bitmapData.rect, new JPEGEncoderOptions(), bytearray);
			return bytearray;
		}
		
		public function getCanvasBitmap():BitmapData {
			var bitmapData:BitmapData = new BitmapData( stage.stageWidth, stage.stageHeight, true, 0x00FFFFFF );
			bitmapData.draw(contenido);
			return bitmapData;
		}
		
		public function saveJpegFile(bytearray:ByteArray, nosend:String=null):String {
			if (bytearray==null) return "<error>";
			bytearray.position=0; // reset to start
			
				var today = new Date();
				var seconds:String = today.getSeconds();
				var minutes:String = today.getMinutes();
				var hours:String = today.getHours();
				var dat:String = today.getDate();
				var month:String = today.getMonth()+1;
				var year:String = today.getFullYear();
				
				if (hours.length<2) hours="0"+hours;
				if (minutes.length<2) minutes="0"+minutes;
				if (seconds.length<2) seconds="0"+seconds;
				if (dat.length<2) dat="0"+dat;
				if (month.length<2) month="0"+month
				
			if (filenameSave==null) filenameSave="";
			var filename:String="";
			if (nosend==null) { // guardar normal
				filename=urlSave+"/"+filenameSave+hours+minutes+seconds+"_"+dat+month+year+".jpg";
			} else {
				filename=urlSave+"/nosend/"+parseMail(nosend)+"_"+hours+minutes+seconds+"_"+dat+month+year+".jpg";
			}
			trace("filename: "+filename);
								
			var file:File = File.documentsDirectory.resolvePath(filename);
			var stream:FileStream=new FileStream();
			stream.open(file, FileMode.WRITE);
			stream.writeBytes(bytearray);
			stream.close();
			
			return filename;
		}
		
		public function parseMail(input:String=""):String {
			var output:String="";
			var parts:Array=input.split("/");
			output=parts.join("(barra)");
			trace(output);
			return output;
		}
		
		public function canvasPrePreEmail(e:Event=null) {
			// comprueba si tengo "To:" fijo...
			// o si es necesario mostrar el teclado
			if (mail_to!=null) {
				// tengo un "To:" fijado... directamente enviar
				canvasPreEmail();
			} else {
				// no tengo "To:" fijo... activar teclado
				(teclado as Teclado).activar();
			}
		}
		
		public function canvasPreEmail(e:Event=null) {
			if (toEmail<=-1 && !onBoton) {
				onBoton=true;
				drawing = false;
				brushReady=false;
				toEmail=10;
				UI.visible=false;
				aplicarFlips(false);
			}
		}
		
		public function canvasEmail(e:Event) {
			UI.visible=false;
			toEmail=-1;
			
			if (mailer==null) {
				mailer=new SMTPMailer(this.mail_server,25);
				mailer.addEventListener(SMTPEvent.CONNECTED, mail_connected);
				mailer.addEventListener(IOErrorEvent.IO_ERROR, mail_noConnection);
				//mailer.addEventListener(SMTPEvent.AUTHENTICATED, mail_auth);
				//mailer.addEventListener(SMTPEvent.DISCONNECTED, mail_info);
				//mailer.addEventListener(SMTPEvent.BAD_SEQUENCE, mail_info);
				//mailer.addEventListener(SMTPEvent.MAIL_SENT, mail_info);
				//mailer.addEventListener(SMTPEvent.MAIL_ERROR, mail_err);
			}
			
			// test connection
			mailer.connect(this.mail_server, 25);
			// if CONNECTED will send the email
			// if not Connected, will save to disc
		}
		public function mail_connected(e:SMTPEvent) {
			trace("CONNECTED: ");
			canvasEmailSend(true);
		}
		public function mail_noConnection(e:IOErrorEvent) {
			trace("NO CONNECTION: "+e.text);
			//mailer=null; // try to connect later (creating a new mailer)
			canvasEmailSend(false);
		}
		//public function mail_auth(e:SMTPEvent) {trace("auth: "+(e.result as SMTPInfos).message);}
		//public function mail_err(e:SMTPEvent) {trace("err: "+(e.result as SMTPInfos).message);}
		//public function mail_info(e:SMTPEvent) {trace("info: "+(e.result as SMTPInfos).message);}
		
		public function canvasEmailSend(online:Boolean=false) {
			// capturar imagen (esto tambien hace save)
			var bytearray:ByteArray=getEncodedCanvas();
			// read body text file
			var file:File = File.applicationDirectory.resolvePath(this.mail_body);
			if (!file.exists) {trace("body doesnt exists: "+this.mail_body);return;}
			var stream:FileStream=new FileStream();
			var body:ByteArray=new ByteArray();
			stream.open(file, FileMode.READ);
			stream.readBytes(body);
			stream.close();
			// set current target recipient
			var actualTo:String=this.mail_to;
			if (actualTo==null) actualTo=teclado.getValor();
			trace("mail to:"+actualTo);
			
			if (online) { // authenticate and send
				//mailer.connect(this.mail_server, 25);
				mailer.authenticate(this.mail_user, this.mail_pass);
    			mailer.sendAttachedMail(this.mail_from,actualTo,this.mail_subject,body.toString(), bytearray,this.mail_attach);
				trace("mail enviado");
				// guardar imagen (opcional)
				if (this.mail_save) {
					saveJpegFile(bytearray);
					trace("imagen guardada");
				}
			} else { // save on "nosend" folder
				saveJpegFile(bytearray,actualTo);
			}
	
			// restaurar Entorno
			aplicarFlips(true);
			onDialog=false;
			UI.visible=showUI;
			brushReady=true;
			if (onBoton) onBotonTimer.start();
		}
		
		// -------------------------------------------------------------
		
		public function ttrace(m:Object) {
			trace(m);
		}
		
		public function wait(e:Event) {
			if (toSave==0) canvasSave(e); else if (toSave>-1) toSave--;
			if (toPrint==0) canvasPrint(e); else if (toPrint>-1) toPrint--;
			if (toEmail==0) canvasEmail(e); else if (toEmail>-1) toEmail--;
		}
		
		function brushLoaded(e:Event):void {
		   while (currentBrush.numChildren>0)	currentBrush.removeChildAt(0);
		   while (currentBrushBorde.numChildren>0) currentBrushBorde.removeChildAt(0);

		   var myBitmapData:BitmapData = new BitmapData(brushLoader.width, brushLoader.height,true,0x00000000);
		   myBitmapData.draw(brushLoader);
		   var myBitmap:Bitmap = new Bitmap;
		   myBitmap.bitmapData = myBitmapData;
		   myBitmap.x-=(myBitmap.width/2);
		   myBitmap.y-=(myBitmap.height/2);
		   myBitmap.smoothing=true;
		   currentBrush.addChild(myBitmap);
		   step=(currentBrush.width*scale*spacing);
				
		   currentBrushBorde.scaleX=1;
		   currentBrushBorde.scaleY=1;
		   var myBitmap2:Bitmap = new Bitmap;
		   myBitmap2.bitmapData = myBitmapData.clone();
		   myBitmap2.x-=(myBitmap2.width/2);
		   myBitmap2.y-=(myBitmap2.height/2);
		   myBitmap2.smoothing=true;
		   currentBrushBorde.addChild(myBitmap2);
		   stepBorde=(currentBrushBorde.width*scale*spacing*currentBordeSize);
		   currentBrushBorde.scaleX=currentBordeSize;
		   currentBrushBorde.scaleY=currentBordeSize;

		   setColor(currentColor);
		   
		   brushReady=true;
		   trace("brush loaded. (goma: "+borrando+")");
		}
		
		public function loadBrush(n:Number, goma:Boolean=false, newSpacing=undefined, newScale=undefined, forceBorde=0, forceGotas=0, newBordeSize=NaN, newGotaSize=NaN) {
			brushReady=false;
			if (goma) borrando=BlendMode.ERASE; else borrando=null;
			if (newSpacing!=undefined) spacing=newSpacing;
			if (!(spacing>0)) drawing = false;
			if (newScale!=undefined) scale=newScale;
			trace("init loadBrush "+n+" ["+pinceles[n]+"]");
			brushLoader.load(new URLRequest(pinceles[n]));
			
			if (forceBorde==1)
				paintingBorde=borderTick.visible=true;
			else if (forceBorde==-1)
				paintingBorde=borderTick.visible=false;
			
			if (forceGotas==1)
				gotas=gotasTick.visible=true;
			else if (forceGotas==-1)
				gotas=gotasTick.visible=false;
				
			if (isNaN(newBordeSize)) 
				currentBordeSize=bordeSize;
			else
				currentBordeSize=newBordeSize;
				
			if (isNaN(newGotaSize))
				gotaSize=size;
			else
				gotaSize=newGotaSize;
				
			trace("GOTASIZE: "+gotaSize+"  (size: "+size+")"); 
		}
		
		public function setColor(color:ColorTransform) {
			var myBitmap:Bitmap=(currentBrush.getChildAt(0) as Bitmap);
		    var trect:Rectangle = new Rectangle(0,0,myBitmap.width,myBitmap.height);
			var reset:ColorTransform=new ColorTransform(1,1,1,1,255,255,255);
			myBitmap.bitmapData.colorTransform(trect,reset);
		    myBitmap.bitmapData.colorTransform(trect,color);
			currentColor=color;
			
			var myBitmap2:Bitmap=(currentBrushBorde.getChildAt(0) as Bitmap);
			//var bcolor:ColorTransform=new ColorTransform(bordeColor);
			myBitmap2.bitmapData.colorTransform(trect,reset);
			myBitmap2.bitmapData.colorTransform(trect,bordeColor);
		}
		
		public function gotasSwap(e:Event) {
			if (!onBoton || e==null ) {
				onBoton=(e!=null);
				trace("gotas swap: ");
				gotas=!gotas;
				gotasTick.visible=gotas;
				if (onBoton) onBotonTimer.start();
			}
		}
		
		public function graySwap(e:Event) {
			if (!onBoton || e==null ) {
				onBoton=(e!=null);
				trace("gray swap");
				if (onBoton) onBotonTimer.start();

				grayEffect=!grayEffect;
				if (grayEffect) {
					// activar
					addEventListener(Event.ENTER_FRAME, graySmoothUp);
					removeEventListener(Event.ENTER_FRAME, graySmoothDown);
				} else {
					// desactivar
					addEventListener(Event.ENTER_FRAME, graySmoothDown);
					removeEventListener(Event.ENTER_FRAME, graySmoothUp);
				}
			}
		}
		
		public function graySmoothUp(e:Event) {
			grayLevel+=graySpeed;
			var colorMatrix:Array=new Array();
			colorMatrix.push((0.25*grayLevel)+(1-grayLevel), 0.25*grayLevel, 0.25*grayLevel, 0, 0); //R
			colorMatrix.push(0.25*grayLevel, (0.25*grayLevel)+(1-grayLevel), 0.25*grayLevel, 0, 0); //G
			colorMatrix.push(0.25*grayLevel, 0.25*grayLevel, (0.25*grayLevel)+(1-grayLevel), 0, 0); //B
			colorMatrix.push(0,0,0,1,0); // A
			var colorFilter:Array=new Array();
			colorFilter.push(new ColorMatrixFilter(colorMatrix));
			contenido.filters=colorFilter;
			if (grayLevel>=1) removeEventListener(Event.ENTER_FRAME, graySmoothUp);
		}
		
		public function graySmoothDown(e:Event) {
			grayLevel-=graySpeed;
			var colorMatrix:Array=new Array();
			colorMatrix.push((0.25*grayLevel)+(1-grayLevel), 0.25*grayLevel, 0.25*grayLevel, 0, 0); //R
			colorMatrix.push(0.25*grayLevel, (0.25*grayLevel)+(1-grayLevel), 0.25*grayLevel, 0, 0); //G
			colorMatrix.push(0.25*grayLevel, 0.25*grayLevel, (0.25*grayLevel)+(1-grayLevel), 0, 0); //B
			colorMatrix.push(0,0,0,1,0); // A
			var colorFilter:Array=new Array();
			colorFilter.push(new ColorMatrixFilter(colorMatrix));
			contenido.filters=colorFilter;
			if (grayLevel<=0) removeEventListener(Event.ENTER_FRAME, graySmoothDown);
		}
		
		public function muralLaunch(e:Event=null) {
			if (this.muralModo==this.muralModo_direct) return; // en este modo, no se lanzan trazos
			trace("lanzar mural");
			if (muralTemp==null) {
				// copiar borde (debajo)
				muralTemp=new Bitmap(canvasBorde.bitmapData.clone());
				// copiar canvas (encima con alpha)
				//muralTemp.bitmapData.draw(canvasBorde.bitmapData,null,null,);
				muralTemp.bitmapData.copyPixels(canvas.bitmapData,canvas.bitmapData.rect,new Point(0,0),null,null,true);
				// agregar muralTemp a mural (para transicion)
				muralTemp.cacheAsBitmap=true;
				mural.addChild(muralTemp);
				mural.cacheAsBitmap=true;
				// vaciar canvas y matar gotas
				canvasClear(true);
				// elegir punto y escala de destino
				var destScale:Number=muralScaleMin+(Math.random()*(muralScaleMax-muralScaleMin));
				var destX:Number=Math.random()*stage.stageWidth*(1-destScale);
				var destY:Number=Math.random()*stage.stageHeight*(1-destScale);
				// lanzar transicion
				TweenLite.to(muralTemp,muralTime,{x:destX, y:destY, scaleX:destScale, scaleY:destScale, onComplete:muralComplete});
			} else trace("animacion en transito.... try later!");
		}
		
		public function muralComplete(e:Event=null) {
			// al termnar transicion...
			if (muralFinal.bitmapData==null) muralFinal.bitmapData=new BitmapData(stage.stageWidth,stage.stageHeight,true,0x00000000);
			// copiar muralTemp en muralFinal (aplicando alpha y matriz de destino)
			muralFinal.bitmapData.draw(muralTemp,muralTemp.transform.matrix,null,BlendMode.NORMAL,null,false);
			// eliminar muralTemp
			mural.removeChild(muralTemp);
			muralTemp=null;
		}
		
		public function muralMaskTransition(e:Event=null) {
			trace("desvelar muralBack");
			TweenLite.to(muralMask,muralTime,{alpha:1});
		}
		
		public function startDrawing(e:MouseEvent) {
			//canvas.graphics.moveTo( mouseX, mouseY);
			if (!onDialog) {
				pintaPunto(mouseX,mouseY,false);
				if (paintingBorde || borrando!=null) pintaPunto(mouseX,mouseY,true);
				oldX=mouseX;
				oldY=mouseY;
				if (spacing>0)	drawing = true;
			}
		}
		
		public function draw(event:MouseEvent){
			onBoton=false;
			/*
			if (!event.buttonDown) {
				stopDrawing(event);
				return;
			}
			//*/
			if(drawing && brushReady){
				if (gotas && borrando==null) {
					spacingCount-=(Math.abs(mouseX-oldX)+Math.abs(mouseY-oldY));
					if (spacingCount <= 0) {
						var vari=1+((Math.random()*2*spacingGotasVar)-spacingGotasVar);
						spacingCount=spacingGotas*vari;
						var variScale=1+(Math.random()*scaleVar*2)-scaleVar;
						var variVel=1+((Math.random()*2*velVar)-velVar);
						var variLargo=1+((Math.random()*2*largoVar)-largoVar);
						//lanzar nueva gota
						var g:Gota=new Gota(canvas,mouseX,mouseY,currentBrush,gotaSize*variScale,vel*variVel,largo*variLargo);
						arrayGotas.push(g);
					}
				}
				pintaLinea(mouseX,mouseY,false);
				if (paintingBorde || borrando!=null) pintaLinea(mouseX,mouseY,true);
				oldX=mouseX; oldY=mouseY;
			}
		}
	
		public function stopDrawing(event:MouseEvent){
			drawing = false;
		}

		public function pintaPunto(X:int,Y:int,enBorde:Boolean=false) {
			if (brushReady) {
				var temp:Matrix = new Matrix();
				if (enBorde) {
					temp.scale(scale*currentBordeSize,scale*currentBordeSize);
					temp.translate(X, Y);
					canvasBorde.bitmapData.draw(currentBrushBorde,temp,null,borrando);
				} else {
					temp.scale(scale,scale);
					temp.translate(X, Y);
					canvas.bitmapData.draw(currentBrush,temp,null,borrando);
				}
			}
		}
		
		public function pintaLinea(tX:int, tY:int,enBorde:Boolean=false) {
			if (brushReady) {
				var distX:Number;
				var distY:Number;
				var numX:Number;
				var numY:Number;
				var numSteps:Number;
				var stepX:Number;
				var stepY:Number;
				var tempX:Number;
				var tempY:Number;
				var i:Number;
				
				distX=(tX-oldX);
				distY=(tY-oldY);
				if (!enBorde) {
					numX=distX/step;
					numY=distY/step;
					numSteps = Math.max(Math.abs(numX),Math.abs(numY));
					stepX= distX/numSteps;
					stepY = distY/numSteps;
					tempX=oldX;
					tempY=oldY;
					for (i=0;i<numSteps;i++,tempX+=stepX,tempY+=stepY) pintaPunto(tempX,tempY,false);
				} else {
					numX=distX/stepBorde;
					numY=distY/stepBorde;
					numSteps = Math.max(Math.abs(numX),Math.abs(numY));
					stepX= distX/numSteps;
					stepY = distY/numSteps;
					tempX=oldX;
					tempY=oldY;
					for (i=0;i<numSteps;i++,tempX+=stepX,tempY+=stepY) pintaPunto(tempX,tempY,true);
				}
			}
		}

	}
	
}
