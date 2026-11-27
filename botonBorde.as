package  {
	
	import flash.display.MovieClip;
	import flash.events.MouseEvent;
	import flash.events.Event;
	import flash.display.Loader;
	import flash.net.URLRequest;
	import flash.display.Bitmap;
	import flash.events.IOErrorEvent;
	
	public class botonBorde extends boton {
		
		public function botonBorde() {
			// constructor code
			loader = new Loader();
			loader.contentLoaderInfo.addEventListener(Event.COMPLETE, redraw);
			loader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, error);
			this.addChild(loader); 
			//setAction(MouseEvent.MOUSE_DOWN, pulsar);
		}
		
		public override function redraw(e:Event) {
			(loader.content as Bitmap).smoothing=true;
			loader.x=-loader.width/2;
			loader.y=-loader.height/2;
		}
	}
	
}
