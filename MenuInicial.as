package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	import flash.events.MouseEvent;
	import flash.events.KeyboardEvent;
	import flash.ui.Keyboard;
	import flash.display.Loader;
	import flash.net.URLRequest;
	import com.greensock.TweenLite;
	import com.greensock.events.LoaderEvent;
	import flash.display.LoaderInfo;
	import flash.display.Loader;
	import flash.events.IOErrorEvent;
	
	public class MenuInicial extends MovieClip {
		
			var r:PaintBrush;
			var paneles:MovieClip;
			var numPaneles:Number=2;
			var anchoTotal:Number;
			var ancho:Number;
			var anchoMargen:Number;
			var numFilas:Number=2;
			var altoTotal:Number;
			var alto:Number;
			var altoMargen:Number;
			var fondoUrl:String=null;
			var centerlast:Boolean=false;
			// margenes de la pantalla, para recentrar los elementos
			var top:Number=0;
			var bottom:Number=0;
			var left:Number=0;
			var right:Number=0;
		
		public function MenuInicial() {
			// constructor code
			stop();
			visible=false;
			addEventListener(Event.ADDED_TO_STAGE, init);
		}
		
		public function init(e:Event=null) {
			// crear los paneles y ponerles su evento
			r=(root as PaintBrush);
			anchoTotal=stage.stageWidth-left-right;
			ancho = anchoTotal/(numPaneles+1);
			anchoMargen= ancho/(numPaneles+1);
			altoTotal=stage.stageHeight-top-bottom;
			alto = altoTotal/(numFilas+1);
			altoMargen = alto /(numFilas+1);
			
			if (fondoUrl!=null) { // cargar fondo
				var fondoImagen:Loader=new Loader();
				this.addChild(fondoImagen);
				fondoImagen.contentLoaderInfo.addEventListener(Event.COMPLETE,ajusteFondo);
				fondoImagen.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, error);
				fondoImagen.load(new URLRequest(fondoUrl));
			}
			
			var filaOffset:Number=0;
			var index:uint=0;
			paneles=new MovieClip();
			this.addChild(paneles);
			for (var f:uint=0;f<numFilas;f++) {
				if (centerlast && (r.fondos.length-index)<numPaneles) {
					var huecos:Number=numPaneles-(r.fondos.length-index);
					filaOffset=huecos*(ancho+anchoMargen)*0.5;
				} else filaOffset=0;
				for (var c:uint=0;c<numPaneles;c++) {
					if (index<r.fondos.length) {
						var panel:MovieClip=new MovieClip();
						paneles.addChild(panel);
						panel.x=left+(anchoMargen+(anchoMargen+ancho)*c)+filaOffset;
						panel.y=top+(altoMargen+(altoMargen+alto)*f);
						var fondo:Loader=new Loader(); panel.addChild(fondo);
						fondo.contentLoaderInfo.addEventListener(Event.COMPLETE,ajuste);
						
						if (r.menus[index]!=null) { // cargar imagen especial para menu
							fondo.load(new URLRequest(r.menus[index]));
							trace(index+" => "+r.menus[index]+"  ("+panel.x+", "+panel.y+")");
						} else { // usar fondo (y stencil) para menu
							fondo.load(new URLRequest(r.fondos[index]));
							trace(index+" => "+r.fondos[index]+"  ("+panel.x+", "+panel.y+")");
							if (r.stencils[index]!=null) {
								var stencil:Loader=new Loader(); panel.addChild(stencil);
								stencil.contentLoaderInfo.addEventListener(Event.COMPLETE,ajuste);
								stencil.load(new URLRequest(r.stencils[index]));
							}	
						}
						panel.name=(index+1).toString();
						panel.addEventListener(MouseEvent.MOUSE_OVER, pulsar);
						index++;
					}
				}
			}
		}
		
		public function error(e:IOErrorEvent=null) {
			var p:PaintBrush = (parent as PaintBrush);
			if (p!=null) {
				p.showAlert(e.text);
			}
		}
		
		public function ajusteFondo(e:Event) {
			var l:LoaderInfo=(e.target as LoaderInfo);
			var t:Loader=(l.content.parent as Loader);
			t.width=stage.stageWidth;
			t.height=stage.stageHeight;
			//trace(t.x+", "+t.y+" ("+t.width+", "+t.height+")");
		}
		
		public function ajuste(e:Event) {
			var l:LoaderInfo=(e.target as LoaderInfo);
			var t:Loader=(l.content.parent as Loader);
			t.width=this.ancho;
			t.height=this.alto;
			trace(t.x+", "+t.y+" ("+t.width+", "+t.height+")");
		}
		
		public function activar() {
			// parent es UI,  parent de parent es PaintBrush
			r.drawing=false;
			r.brushReady=false;
			r.onDialog=true;
			// reload imagenes de los paneles
			for (var index:uint=0;index<paneles.numChildren;index++) {
				var panel:MovieClip=(paneles.getChildAt(index) as MovieClip);
				var fondo:Loader=(panel.getChildAt(0) as Loader);
				if (r.menus[index]!=null) { // cargar imagen especial para menu
					fondo.load(new URLRequest(r.menus[index]));
				} else { // usar fondo (y stencil) para menu
					fondo.load(new URLRequest(r.fondos[index]));
					if (r.stencils[index]!=null) {
						var stencil:Loader=(panel.getChild(1) as Loader);
						stencil.load(new URLRequest(r.stencils[index]));
					}
				}
			}
			
			// mostrar menu
			visible=true;
		}
		
		public function pulsar(e:Event) {
			// panel pulsado
			var l:Loader=(e.target as Loader);
			var t:MovieClip=(l.parent as MovieClip);
			var n:Number=Number(t.name);
			trace(n);
			r.cargarFondo(n);
			cerrar();
		}
		
		public function cerrar(e:Event=null) {
			r.brushReady=true;
			visible=false;
			TweenLite.delayedCall(1,postCerrar);
		}
		
		public function postCerrar() {
			r.onDialog=false;
		}
		
	}
	
}
