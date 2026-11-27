package  {
	
	import flash.display.MovieClip;
	import flash.events.MouseEvent;
	import flash.events.Event;
	import flash.events.IOErrorEvent;
	import flash.display.Loader;
	import flash.net.URLRequest;
	import flash.display.Bitmap;
	
	public class botonPincel extends boton {
		
		public var pincelNumber:Number=0;
		//public var loader:Loader;
		public var esGoma:Boolean=false;
		public var spacing:Number=0.1;
		public var size:Number=1;
		public var bordeSize:Number=NaN;
		public var gotaSize:Number=NaN;
		
		public var forceBorde:Number=0;	//0=no force, 1=force true, -1=force no
		public var forceGotas:Number=0;	//0=no force, 1=force true, -1=force no
		
		public function botonPincel() {
			// constructor code
			loader = new Loader();
			loader.contentLoaderInfo.addEventListener(Event.COMPLETE, redraw);
			loader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, error);
			this.addChild(loader); 
			setAction(MouseEvent.MOUSE_OVER, pulsar);
		}
		
		public function pulsar(e:Event) {
			var p:PaintBrush = (parent.parent as PaintBrush);
			p.pincelTick.x=this.x;
			p.pincelTick.y=this.y;
			p.loadBrush(pincelNumber,esGoma, spacing, size, forceBorde, forceGotas, bordeSize, gotaSize );
		}
		
		public function setBrush(n:Number, url:String) {
			pincelNumber=n;
			loader.load(new URLRequest(url));
		}
		
		public function setGoma(s:Boolean) {
			esGoma=s;
		}
		
		public function setForceBorde(force:Boolean) {
			if (force) forceBorde=1 else forceBorde=-1;
		}
		
		public function setForceGotas(force:Boolean) {
			if (force) forceGotas=1 else forceGotas=-1;
		}
		
		public function setBordeSize(s:Number) {
			bordeSize=s;
		}
		
		public function setGotaSize(s:Number) {
			gotaSize=s;
		}
		
		public override function redraw(e:Event) {
			(loader.content as Bitmap).smoothing=true;
			loader.x=-loader.width/2;
			loader.y=-loader.height/2;
		}
	}
	
}
