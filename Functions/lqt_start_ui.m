function varargout = lqt_start_ui(varargin)
%LQT_START_UI M-file for lqt_start_ui.fig
%      LQT_START_UI, by itself, creates a new LQT_START_UI or raises the existing
%      singleton*.
%
%      H = LQT_START_UI returns the handle to a new LQT_START_UI or the handle to
%      the existing singleton*.
%
%      LQT_START_UI('Property','Value',...) creates a new LQT_START_UI using the
%      given property value pairs. Unrecognized properties are passed via
%      varargin to lqt_start_ui_OpeningFcn.  This calling syntax produces a
%      warning when there is an existing singleton*.
%
%      LQT_START_UI('CALLBACK') and LQT_START_UI('CALLBACK',hObject,...) call the
%      local function named CALLBACK in LQT_START_UI.M with the given input
%      arguments.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help lqt_start_ui

% Last Modified by GUIDE v2.5 14-May-2020 13:33:43

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @lqt_start_ui_OpeningFcn, ...
                   'gui_OutputFcn',  @lqt_start_ui_OutputFcn, ...
                   'gui_LayoutFcn',  [], ...
                   'gui_Callback',   []);
if nargin && ischar(varargin{1})
   gui_State.gui_Callback = str2func(varargin{1});
end

if nargout
    [varargout{1:nargout}] = gui_mainfcn(gui_State, varargin{:});
else
    gui_mainfcn(gui_State, varargin{:});
end
% End initialization code - DO NOT EDIT


% --- Executes just before lqt_start_ui is made visible.
function lqt_start_ui_OpeningFcn(hObject, eventdata, handles, varargin)
% This function has no output args, see OutputFcn.
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% varargin   unrecognized PropertyName/PropertyValue pairs from the
%            command line (see VARARGIN)

f = filesep;

% get path to toolkit
[lqt_path, ~,~] = fileparts(which('lqt_start_ui.m'));

% show lesion image
lesion_img = imread([lqt_path f 'lesion_image.png']);
axes(handles.axes1);
imshow(lesion_img);

% show parcel image
parcel_img = imread([lqt_path f 'parcel_image.png']);
axes(handles.axes2);
imshow(parcel_img);

% show tdi image
tdi_img = imread([lqt_path f 'tdi_image.png']);
axes(handles.axes3);
imshow(tdi_img);

% show graph image
graph_img = imread([lqt_path f 'graph_image.png']);
axes(handles.axes4);
imshow(graph_img);


% Choose default command line output for lqt_start_ui
handles.output = hObject;

% Update handles structure
guidata(hObject, handles);

% UIWAIT makes lqt_start_ui wait for user response (see UIRESUME)
% uiwait(handles.figure1);


% --- Outputs from this function are returned to the command line.
function varargout = lqt_start_ui_OutputFcn(hObject, eventdata, handles)
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;


% --- Executes on button press in process_button.
function process_button_Callback(hObject, eventdata, handles)
% hObject    handle to process_button (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
util_ui_process_menu;


% --- Executes on button press in summary_button.
function summary_button_Callback(hObject, eventdata, handles)
% hObject    handle to summary_button (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
util_ui_view_menu;