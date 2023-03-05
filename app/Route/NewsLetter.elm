module Route.NewsLetter exposing (ActionData, Data, route, RouteParams, Msg, Model)

{-|

@docs ActionData, Data, route, RouteParams, Msg, Model

-}

import BackendTask
import Css
import Css.Global
import Effect
import ErrorPage
import FatalError
import Form
import Form.Field
import Form.Validation
import Head
import Html.Styled as Html
import Html.Styled.Attributes as Attr
import Pages.Msg
import Pages.PageUrl
import Path
import Platform.Sub
import RouteBuilder
import Server.Request
import Server.Response
import Shared
import Tailwind.Breakpoints as BP
import Tailwind.Theme as TU
import Tailwind.Utilities as TU
import View


type alias Model =
    {}


type alias Msg =
    ()


type alias RouteParams =
    {}


route : RouteBuilder.StatefulRoute RouteParams Data ActionData Model Msg
route =
    RouteBuilder.serverRender
        { data = data
        , action = action
        , head = head
        }
        |> RouteBuilder.buildNoState { view = view }


type alias Data =
    {}


type alias ActionData =
    {}


data :
    RouteParams
    ->
        Server.Request.Parser
            (BackendTask.BackendTask
                FatalError.FatalError
                (Server.Response.Response Data ErrorPage.ErrorPage)
            )
data routeParams =
    Server.Response.render {}
        |> BackendTask.succeed
        |> Server.Request.succeed


head : RouteBuilder.StaticPayload Data ActionData RouteParams -> List Head.Tag
head app =
    []


view :
    Maybe Pages.PageUrl.PageUrl
    -> Shared.Model
    -> RouteBuilder.StaticPayload Data ActionData RouteParams
    -> View.View (Pages.Msg.Msg Msg)
view maybeUrl sharedModel app =
    { title = "NewsLetter"
    , body =
        [ Html.toUnstyled
            (Html.div
                []
                [ Css.Global.global TU.globalStyles
                , newsLetterCardView app
                ]
            )
        ]
    }


newsLetterCardView :
    RouteBuilder.StaticPayload Data ActionData RouteParams
    -> Html.Html (Pages.Msg.Msg msg)
newsLetterCardView app =
    Html.main_
        [ Attr.css []
        ]
        [ Html.h1
            [ Attr.css
                [ BP.lg [ TU.text_8xl, TU.text_color TU.red_300 ]
                , BP.md [ TU.text_6xl, TU.text_color TU.orange_300, TU.text_right ]
                , BP.sm [ TU.text_5xl, TU.text_color TU.green_300, TU.text_left ]
                , TU.text_2xl
                , TU.text_center
                ]
            ]
            [ Html.text "Subscribe!" ]
        , Html.p
            [ Attr.css [ TU.text_6xl ] ]
            [ Html.text "Don't miss any of the action!" ]
        , Form.renderStyledHtml [] (\_ -> Nothing) app () finalForm
        ]


finalForm :
    Form.FinalForm
        String
        (Form.Validation.Combined String ())
        data
        (Form.Context String data
         -> List (Html.Html (Pages.Msg.Msg msg))
        )
        msg
finalForm =
    Form.toDynamicTransition "form" form


form : Form.StyledHtmlForm String () input msg
form =
    Form.init
        { combine = Form.Validation.succeed ()
        , view = \_ -> []
        }


action :
    RouteParams
    ->
        Server.Request.Parser
            (BackendTask.BackendTask
                FatalError.FatalError
                (Server.Response.Response ActionData ErrorPage.ErrorPage)
            )
action routeParams =
    Server.Response.render {}
        |> BackendTask.succeed
        |> Server.Request.succeed
