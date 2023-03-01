module Route.NewsLetter exposing (ActionData, Data, route, RouteParams, Msg, Model)

{-|

@docs ActionData, Data, route, RouteParams, Msg, Model

-}

import BackendTask
import Css.Global
import Effect
import ErrorPage
import FatalError
import Form
import Form.Field
import Form.Validation
import Head
import Html
import Html.Styled
import Html.Styled.Attributes
import Pages.Msg
import Pages.PageUrl
import Path
import Platform.Sub
import RouteBuilder
import Server.Request
import Server.Response
import Shared
import Tailwind.Theme
import Tailwind.Utilities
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
        [ Html.Styled.toUnstyled
            (Html.Styled.div
                []
                [ Css.Global.global Tailwind.Utilities.globalStyles
                , newsLetterCardView app
                ]
            )
        ]
    }


newsLetterCardView :
    RouteBuilder.StaticPayload Data ActionData RouteParams
    -> Html.Styled.Html (Pages.Msg.Msg msg)
newsLetterCardView app =
    Html.Styled.div
        []
        [ Form.renderStyledHtml [] (\_ -> Nothing) app () finalForm ]


finalForm :
    Form.FinalForm
        String
        (Form.Validation.Combined String ())
        data
        (Form.Context String data
         -> List (Html.Styled.Html (Pages.Msg.Msg msg))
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
