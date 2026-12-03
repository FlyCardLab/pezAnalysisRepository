function h = pezGuiControl(parent,style,str,pos,fontSize,backColor,varargin)
%PEZGUICONTROL Create one uicontrol for the flyPez control GUI.
%   The control is created with fontsize in points. Then the fontunits
%   change to normalized, so the text scales with the figure. This is the
%   same two-step sequence that the figure defaults require.
%   Extra name/value pairs (for example 'HorizontalAlignment','left') pass
%   to uicontrol after the common properties.

h = uicontrol(parent,'Style',style,'Units','normalized',...
    'fontsize',fontSize,'string',str,'position',pos,...
    'backgroundcolor',backColor,varargin{:});
set(h,'fontunits','normalized')
end
